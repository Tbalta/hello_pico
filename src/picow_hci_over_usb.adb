with RP.Device;

with CYW43;
with USB.Device.Serial;
with USB.Device;
with USB;
with HAL; use HAL;
with Logger;
with RP.Flash;
with Util;
with Bluetooth;

procedure Picow_HCI_Over_USB is
   Fatal_Error     : exception;
   Max_Packet_Size : constant := 64;

   use type USB.Device.Init_Result;
   Status : USB.Device.Init_Result;

   Message : String (1 .. Max_Packet_Size);
   Length  : HAL.UInt32;

   CYW_Driver_Started : Boolean := False;

begin

   if not Util.USB_Stack.Register_Class (Util.USB_Serial'Unchecked_Access) then
      raise Fatal_Error with "Failed to register USB Serial device class";
   end if;

   if not Util.USB_Stack.Register_Class
            (Bluetooth.BT_USB_Serial'Unchecked_Access)
   then
      raise Fatal_Error with "Failed to register USB Serial device class";
   end if;

   Status :=
     Util.USB_Stack.Initialize
       (Controller      => RP.Device.UDC'Access,
        Manufacturer    => USB.To_USB_String ("Raspberry Pi"),
        Product         => USB.To_USB_String ("Ada HCI over USB"),
        Serial_Number   => USB.To_USB_String ("42"),
        Max_Packet_Size => Max_Packet_Size);

   if Status /= USB.Device.Ok then
      raise Fatal_Error
        with "USB stack initialization failed: " & Status'Image;
   end if;

   Util.USB_Stack.Start;

   Logger.Set_Printer (Util.Print'Access);
   CYW43.Init;
   CYW_Driver_Started := True;

   loop
      Util.USB_Stack.Poll;

      if CYW_Driver_Started then
         Bluetooth.USB_To_HCI;
         Bluetooth.HCI_To_USB;
      end if;

      if Util.USB_Serial.List_Ctrl_State.DTE_Is_Present then
         Util.USB_Serial.Read (Message, Length);
         if Length = 0 then
            null;
         elsif Message (1 .. Positive (Length)) = "uid" then
            Logger.Log ("UID:" & RP.Flash.Unique_Id'Image);
         elsif Message (1 .. Positive (Length)) = "status" then
            Bluetooth.Status;
         else
            Logger.Log
              ("Unknown Command: " & Message (1 .. Positive (Length)));
         end if;
      end if;
   end loop;
end Picow_HCI_Over_USB;
