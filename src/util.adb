with RP.Device;
with HAL; use HAL;

package body Util is

   procedure Print (Message : String)
   is
      First   : Positive := Message'First;
      Written : HAL.UInt32;
      Max_Try : Natural := 3;
   begin
      while First <= Message'Last and then
            USB_Serial.List_Ctrl_State.DTE_Is_Present
      loop
         USB_Serial.Write (
            RP.Device.UDC,
            Message (First .. Natural'Min (Message'Last, First + 60)),
            Written);
         First := First + Natural (Written);
         USB_Stack.Poll;

         if Written = 0 then
            Max_Try := Max_Try - 1;
         end if;
         exit when Max_Try = 0;
      end loop;
   end Print;

end Util;