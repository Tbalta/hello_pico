with Interfaces.C;
with HAL; use HAL;
with CYW43;
with Logger;
with RP.Device;
with Util;

package body Bluetooth is
   use type Interfaces.C.int;

   HCI_Buffer_Size : constant := 2048;
   Hex_Digits      : constant String := "0123456789ABCDEF";

   RX_State              : USB_RX_State := (others => <>);
   RX_Transmission_Count : Unsigned_32 := 0;
   TX_Transmission_Count : Unsigned_32 := 0;

   procedure Dump_Hex
     (Data : Storage_Array; Data_Length : Natural; USB_Write : Boolean)
   is
      Bytes_Per_Line : constant := 32;
      Char_Per_Byte  : constant := 3; -- ' 00'
      Line           : String (1 .. 2 + Bytes_Per_Line * Char_Per_Byte);
      Byte_Sent      : Natural := 0;
   begin
      Line (1 .. 2) := (if USB_Write then "< " else "> ");

      while Byte_Sent < Data_Length loop
         declare
            Count    : constant Natural :=
              Natural'Min (Bytes_Per_Line, Data_Length - Byte_Sent);
            Position : Natural := 3;
            Value    : Natural := 0;
         begin
            for Index in 0 .. Count - 1 loop
               Value :=
                 Natural
                   (Data (Data'First + Storage_Offset (Byte_Sent + Index)));
               Line (Position) := Hex_Digits (Value / 16 + 1);
               Line (Position + 1) := Hex_Digits (Value mod 16 + 1);
               Position := Position + 2;
               if Index < Count - 1 then
                  Line (Position) := ' ';
                  Position := Position + 1;
               end if;
            end loop;
            Logger.Log (Line (1 .. Position - 1));
            Byte_Sent := Byte_Sent + Count;
         end;
      end loop;
   end Dump_Hex;

   HCI_Buffer : aliased Storage_Array (1 .. HCI_Buffer_Size)
   with Alignment => 4;
   --  Todo: Move to task
   -- task body HCI_To_USB is
   procedure HCI_To_USB is
      Length       : aliased Unsigned_32 := 0;
      Write_Length : HAL.UInt32;
      Result       : Interfaces.C.int;

      Sent  : HAL.UInt32 := 0;
      Total : HAL.UInt32 := 0;
   begin
      if not BT_USB_Serial.List_Ctrl_State.DTE_Is_Present then
         return;
      end if;
      -- while not BT_USB_Serial.List_Ctrl_State.DTE_Is_Present loop
      --    delay 1.0;
      -- end loop;
      -- delay 0.5;
      -- Logger.Log ("Starting HCI USB task");
      --      loop
      Result :=
        CYW43.cyw43_bluetooth_hci_read
          (HCI_Buffer'Address, Unsigned_32 (HCI_Buffer'Length), Length'Access);

      if Result = 0 and then Length > 3 then
         Dump_Hex (HCI_Buffer, Natural (Length - 3), True);
         Total := UInt32 (Length - 3);

         while Sent < Total loop
            Write_Length := UInt32'Min (Total - Sent, 64);
            BT_USB_Serial.Write
              (RP.Device.UDC,
               HCI_Buffer
                 (HCI_Buffer'First + 3 + Storage_Offset (Sent))'Address,
               Write_Length);
            Sent := Sent + Write_Length;
            Util.USB_Stack.Poll;
         end loop;

         TX_Transmission_Count := TX_Transmission_Count + 1;
      end if;
   -- end loop;
   end HCI_To_USB;

   procedure Read_Preamble is
      Packet_Type : HCI_Packet_Type
      with Address => RX_State.Data (RX_State.Data'First)'Address;
      Read_Length : UInt32;

      Preamble_Buffer : aliased Storage_Array (1 .. 10)
         with Alignment => 4;

      Command_Preamble : HCI_Command_Preamble
         with Address => Preamble_Buffer'Address;
      ACL_Preamble     : HCI_ACL_Preamble
         with Address => Preamble_Buffer'Address;
      SCO_Preamble     : HCI_SCO_Preamble
         with Address => Preamble_Buffer'Address;
   begin
      Read_Length := 1;
      BT_USB_Serial.Read (Packet_Type'Address, Read_Length);
      if Read_Length = 0 then
         return;
      end if;

      Read_Length :=
        (case Packet_Type is
           when HCI_Command => HCI_Command_Preamble'Size,
           when HCI_ACL     => HCI_ACL_Preamble'Size,
           when HCI_SCO     => HCI_SCO_Preamble'Size)
        / 8;
      BT_USB_Serial.Read (Preamble_Buffer'Address, Read_Length);
      RX_State.Data (2 .. 1 + Storage_Count (Read_Length)) :=
        Preamble_Buffer (1 .. Storage_Count (Read_Length));

      RX_State.Received_Len := 1 + Storage_Count (Read_Length);
      RX_State.Expected_Len :=
        1
        + Storage_Count (Read_Length)
        + (case Packet_Type is
             when HCI_Command => Storage_Count (Command_Preamble.Length),
             when HCI_ACL     => Storage_Count (ACL_Preamble.Length),
             when HCI_SCO     => Storage_Count (SCO_Preamble.Length));
      RX_State.In_Progress := True;
      Logger.Log
        ("Expecting "
         & Packet_Type'Image
         & " of size:"
         & RX_State.Expected_Len'Image);

   end Read_Preamble;

   procedure USB_To_HCI is
   begin
      if not BT_USB_Serial.List_Ctrl_State.DTE_Is_Present then
         return;
      end if;

      if not RX_State.In_Progress then
         Read_Preamble;
         return;
      end if;

      declare
         Remaining : constant Storage_Count :=
           RX_State.Expected_Len - RX_State.Received_Len;
         --  Todo: find available here
         To_Read   : Storage_Count := Storage_Count'Min (Remaining, 64);
      begin
         BT_USB_Serial.Read
           (RX_State.Data (RX_State.Received_Len + 1)'Address,
            UInt32 (To_Read));
         RX_State.Received_Len := RX_State.Received_Len + To_Read;
      end;

      if RX_State.Received_Len = RX_State.Expected_Len then
         declare
            TX_Buffer :
              Storage_Array (RX_State.Data'First .. RX_State.Received_Len + 3);
            test      : Unsigned_32;
         begin
            TX_Buffer (TX_Buffer'First .. TX_Buffer'First + 3) :=
              (others => 0);
            TX_Buffer (TX_Buffer'First + 3 .. TX_Buffer'Last) :=
              RX_State.Data (RX_State.Data'First .. RX_State.Received_Len);
            Dump_Hex (TX_Buffer, TX_Buffer'Length, False);
            test :=
              CYW43.cyw43_bluetooth_hci_write
                (TX_Buffer'Address, Unsigned_32 (TX_Buffer'Length));
         end;
         RX_Transmission_Count := RX_Transmission_Count + 1;
         RX_State := (others => <>);
      end if;
   end USB_To_HCI;

   procedure Status is
      Packet_Type : HCI_Packet_Type
      with Address => RX_State.Data (RX_State.Data'First)'Address;
   begin
      if not BT_USB_Serial.List_Ctrl_State.DTE_Is_Present then
         Logger.Log ("IDLE - USB Interface disconnected");
         return;
      end if;
      if not RX_State.In_Progress then
         Logger.Log ("No RX transmission ongoing");
      else
         Logger.Log ("Ongoing RX transmission");
         Logger.Log ("   For" & Packet_Type'Image);
         Logger.Log
           ("  "
            & RX_State.Received_Len'Image
            & "B out of "
            & RX_State.Expected_Len'Image);
      end if;

      Logger.Log (" " & TX_Transmission_Count'Image & " TX done");
      Logger.Log (" " & RX_Transmission_Count'Image & " RX done");

   end Status;

end Bluetooth;
