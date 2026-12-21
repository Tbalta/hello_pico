with RP.Device;

with CYW43; use CYW43;
with CY43_Port; use CY43_Port;
with USB.Device.Serial;
with USB.Device;
with USB;
with HAL; use HAL;
with Logger;
with RP.Flash;

procedure Hello_Pico is
   Fatal_Error       : exception;
   Max_Packet_Size   : constant := 64;

   -- USB_Stack         : USB.Device.USB_Device_Stack (Max_Classes => 1);
   -- USB_Serial        : aliased USB.Device.Serial.Default_Serial_Class
   --    (TX_Buffer_Size => Max_Packet_Size,
   --     RX_Buffer_Size => Max_Packet_Size);

   use type USB.Device.Init_Result;
   Status  : USB.Device.Init_Result;

   Message    : String (1 .. Max_Packet_Size);
   Length     : HAL.UInt32;

   CYW_Driver_Started : Boolean := False;
      
begin

   if not Logger.USB_Stack.Register_Class (Logger.USB_Serial'Unchecked_Access) then
      raise Fatal_Error with "Failed to register USB Serial device class";
   end if;

   Status := Logger.USB_Stack.Initialize
      (Controller      => RP.Device.UDC'Access,
       Manufacturer    => USB.To_USB_String ("Raspberry Pi"),
       Product         => USB.To_USB_String ("Ada Echo Test"),
       Serial_Number   => USB.To_USB_String ("42"),
       Max_Packet_Size => Max_Packet_Size);

   if Status /= USB.Device.Ok then
      raise Fatal_Error with "USB stack initialization failed: " & Status'Image;
   end if;


   Logger.USB_Stack.Start;
   -- Logger.Init (Log_Message'Access);
   -- Logger.Log ("Hello from Raspberry Pi Pico with Ada!");

   loop
      Logger.USB_Stack.Poll;

      if Logger.USB_Serial.List_Ctrl_State.DTE_Is_Present then
         Logger.USB_Serial.Read (Message, Length);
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
            Logger.Log ("UID:" & RP.Flash.Unique_Id'Image);
         else
            Logger.USB_Serial.Write (RP.Device.UDC, "Unknown Command: " & Message (1 .. Positive (Length)), Length);
         end if;
      end if;

      -- if CYW_Driver_Started then
      --    CYW43.Set_GPIO (0, Value => 1);
      --    delay 0.25;
      --    CYW43.Set_GPIO (0, Value => 0);
      -- end if;
   end loop;
end Hello_Pico;