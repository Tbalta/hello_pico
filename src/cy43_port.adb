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
      -- Logger.Log ("Setting up GPIO for CYW43...");
      -- GSPI.Initialize (WL_GSPI);
      -- WL_REG_ON.Configure (Output, RP.GPIO.Pull_Up);
      -- WL_REG_ON.Clear;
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

   function Swap16 (X : HAL.UInt32) return HAL.UInt32 is
      (Shift_Right (X, 16) or Shift_Left (X, 16));

   function cyw43_spi_transfer (
      Self : System.Address;
      TX : System.Address;
      TX_Len : size_t;
      RX : System.Address;
      RX_Len : size_t) return int
   is
      use GSPI.Registers;
      Cmd : GSPI.Registers.Command := (Read, Incremental_Address, 0, REG_TEST_RO, 4);
   begin
      Logger.Log ("Starting SPI transfer");
      -- Logger.Log ("  TX Length: " & TX_Len'Image);
      -- Logger.Log ("  RX Length: " & RX_Len'Image);
      if RX_Len > 0 then
         declare
            TX_Data : HAL.UInt32_Array (1 .. Natural (TX_Len / 4))
              with Import, Address => TX;
            RX_Data : HAL.UInt32_Array (1 .. Natural (RX_Len / 4))
              with Import, Address => RX;
         begin
            Logger.Log ("  tx word=" & TX_Data (TX_Data'First)'Image);  --  expect 4210197 (0x004004A0)
            GSPI.Read_Hybrid_B
              (This => WL_GSPI,
               Command => TX_Data (TX_Data'First),
               Result => RX_Data (2));
            RX_Data (RX_Data'First) := 0;
            Logger.Log ("  raw rx =" & RX_Data (2)'Image);              --  expect 4276993709 (0xFEEDBEAD)
         end;
      else
         Logger.Log ("Unsupported transaction");
         loop
            null;
         end loop;
      end if;

      -- if TX_Len > 0 then
      --    declare
      --       TX_Data : HAL.UInt32_Array (0 .. Natural (TX_Len / 8) - 1)
      --         with Import, Address => TX;
      --    begin
      --       GSPI.Write_Raw
      --         (This => WL_GSPI,
      --          Data => TX_Data);
      --    end;
      -- end if;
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