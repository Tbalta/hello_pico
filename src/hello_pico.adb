with RP.Device;

with CYW43; use CYW43;
with USB.Device.Serial;
with USB.Device;
with USB;
with HAL; use HAL;
with Logger;
with RP.Flash;
with Util;
with Bluetooth;
procedure Hello_Pico is
   Fatal_Error       : exception;
   Max_Packet_Size   : constant := 64;

   use type USB.Device.Init_Result;
   Status  : USB.Device.Init_Result;

   Message    : String (1 .. Max_Packet_Size);
   Length     : HAL.UInt32;

   CYW_Driver_Started : Boolean := False;

begin

   if not Util.USB_Stack.Register_Class (Util.USB_Serial'Unchecked_Access) then
      raise Fatal_Error with "Failed to register USB Serial device class";
   end if;

   if not Util.USB_Stack.Register_Class (Bluetooth.BT_USB_Serial'Unchecked_Access) then
      raise Fatal_Error with "Failed to register USB Serial device class";
   end if;

   Status := Util.USB_Stack.Initialize
      (Controller      => RP.Device.UDC'Access,
       Manufacturer    => USB.To_USB_String ("Raspberry Pi"),
       Product         => USB.To_USB_String ("Ada Echo Test"),
       Serial_Number   => USB.To_USB_String ("42"),
       Max_Packet_Size => Max_Packet_Size);

   if Status /= USB.Device.Ok then
      raise Fatal_Error with "USB stack initialization failed: " & Status'Image;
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
         elsif Message (1 .. Positive (Length)) = "start" then
            Logger.Log ("Starting");
            if not CYW_Driver_Started then
               Init;
               CYW_Driver_Started := True;
            end if;
         elsif Message (1 .. Positive (Length)) = "led0" then
            CYW43.Set_GPIO (0, Value => 1);
         elsif Message (1 .. Positive (Length)) = "led1" then
            CYW43.Set_GPIO (1, Value => 1);
         elsif Message (1 .. Positive (Length)) = "led0_off" then
            CYW43.Set_GPIO (0, Value => 0);
         elsif Message (1 .. Positive (Length)) = "led1_off" then
            CYW43.Set_GPIO (1, Value => 0);
         elsif Message (1 .. Positive (Length)) = "uid" then
            --  Todo: Check RP.Flash ld address since it freeze when not included in main exe.
            Logger.Log ("UID:" & RP.Flash.Unique_Id'Image); 
         elsif Message (1 .. Positive (Length)) = "status" then
            Bluetooth.Status;
         else
            Util.USB_Serial.Write (RP.Device.UDC, "Unknown Command: " & Message (1 .. Positive (Length)), Length);
         end if;
      end if;
   end loop;
end Hello_Pico;