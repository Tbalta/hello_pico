with CYW43;
with RP.GPIO; use RP.GPIO;
with RP.PIO; use RP.PIO;
with RP.DMA; use RP.DMA;
with GSPI; use GSPI;
with HAL;   use HAL;
with Logger;
with Ada.Real_Time; use Ada.Real_Time;
with GSPI.Registers;
package body CY43_Port is
   WL_REG_ON : aliased RP.GPIO.GPIO_Point := (Pin => 23);
   WL_CLK : aliased RP.GPIO.GPIO_Point := (Pin => 29);
   WL_DATA : aliased RP.GPIO.GPIO_Point := (Pin => 24);
   WL_CS : aliased RP.GPIO.GPIO_Point := (Pin => 25);

   WL_GSPI : aliased GSPI.GSPI_Port (
                            PIO     => 0,
                            SM      => 0,
                            Offset  => RP.PIO.PIO_Address (0),
                            CLK     => WL_CLK'Access,
                            DAT     => WL_DATA'Access,
                            CS      => WL_CS'Access,
                            Channel => RP.DMA.DMA_Channel_Id (0));

   WL_DEVICE : aliased CYW43.Device (Port => WL_GSPI'Access, REG_ON => WL_REG_ON'Access):

   procedure cyw43_spi_gpio_setup is 
   begin
      WL_REG_ON.Configure (Output,RP.GPIO.Pull_Up);

      WL_DATA.Configure (Output, RP.GPIO.Pull_Both);
      WL_DATA.Clear;

      WL_CS.Configure (RP.GPIO.Output, RP.GPIO.Pull_Both);
      WL_CS.Set;
   end cyw43_spi_gpio_setup;

   procedure Init_Driver is
   begin
      CYW43.Initialize (WL_DEVICE);
   end Init_Driver;

   function cyw43_spi_init(Self : System.Address) return int
   is
   begin
      WL_GSPI.Initialize;
      return 0;
   end cyw43_spi_init;

   function Bswap_32 (X : UInt32) return UInt32 is
      (Shift_Right (X and 16#FF00_0000#, 24) or
         Shift_Right (X and 16#00FF_0000#,  8) or
         Shift_Left  (X and 16#0000_FF00#,  8) or
         Shift_Left  (X and 16#0000_00FF#, 24));

   function cyw43_spi_transfer (
      Self : System.Address;
      TX : System.Address;
      TX_Len : size_t;
      RX : System.Address;
      RX_Len : size_t) return int
   is
      use GSPI.Registers;
   begin
      if RX_Len > 0 then
         --  SPI Read call
         --  In that case TX_Data (1) contains contains the CMD, TX_Len is ignored and assumed to be 4 bytes (32bits)
         --  The destination data of the read is always offseted by the TX_Len, so 4 bytes in our case, therefore
         --  Data is being written at RX_Data (2) and not RX_Data (1)
         declare
            TX_Data : HAL.UInt32_Array (1 .. 1)
              with Import, Address => TX;
            RX_Data : HAL.UInt32_Array (1 .. Natural (RX_Len / 4))
              with Import, Address => RX;
         begin
            GSPI.Read
              (This => WL_GSPI,
               Command => Bswap_32 (TX_Data (TX_Data'First)),
               Data => RX_Data (2 .. RX_Data'Last));
            RX_Data (RX_Data'First) := 0;
            for D of RX_Data loop
               D := Bswap_32 (D);
            end loop;
         end;
      elsif TX_Len > 0 then
         -- SPI Write call
         -- As for read, TX_Data (1) contains the CMD
         -- TX_Data need to be bswapped because the dma does not do it
         declare
            TX_Data : HAL.UInt32_Array (1 .. Natural (TX_Len / 4))
               with Import, Address => TX;
            Swapped_Data : HAL.UInt32_Array (1 .. Natural (TX_Len / 4));
         begin
            for I in Swapped_Data'Range loop
               Swapped_Data (I) := Bswap_32 (TX_Data (I));
            end loop;

            GSPI.Write (This => WL_GSPI,
                        Command => Swapped_Data (TX_Data'First),
                        Data => Swapped_Data (2 .. TX_Data'Last));
         end;
      else
         Logger.Log ("Unsupported transaction");
         loop
            null;
         end loop;
      end if;

      return 0;
   end cyw43_spi_transfer;

   procedure cyw43_delay_ms (MS : Integer)
   is
   begin
      delay To_Duration (Milliseconds (MS));
   end cyw43_delay_ms;

   procedure cyw43_delay_us (US : Integer)
   is
   begin
      delay To_Duration (Microseconds (US));
   end cyw43_delay_us;

   procedure cyw43_spi_reset
   is
   begin
      WL_REG_ON.Clear;
      delay 0.020;
      WL_REG_ON.Set;
      delay 0.250;

      WL_DATA.Configure (Input, RP.GPIO.Floating);

   end cyw43_spi_reset;

end CY43_Port;