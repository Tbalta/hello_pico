with System.Storage_Elements; use System.Storage_Elements;
with Interfaces;              use Interfaces;
with USB.Device.Serial;
with USB.Device;
with USB;

package Bluetooth
is
   pragma Elaborate_Body;

   --  7. USB Bulk Serialization mode
   type HCI_Packet_Type is (HCI_Command, HCI_ACL, HCI_SCO)
      with Size => 8;
   for HCI_Packet_Type use (
      HCI_Command => 16#1#,
      HCI_ACL     => 16#2#,
      HCI_SCO     => 16#3#);
   
   type HCI_Command_Preamble is record
      OP_Code       : Unsigned_16;
      Length        : Unsigned_8;
   end record;
   for HCI_Command_Preamble use record
      OP_Code at 0 range  0 .. 15;
      Length  at 0 range 16 .. 23;
   end record;
   
   type HCI_ACL_Preamble is record
      Handle        : Unsigned_16;
      Length        : Unsigned_16;
   end record;
   for HCI_ACL_Preamble use record
      Handle  at 0 range  0 .. 15;
      Length  at 0 range 16 .. 31;
   end record;

   type HCI_SCO_Preamble is record
      Handle        : Unsigned_16;
      Length        : Unsigned_8;
   end record;
   for HCI_SCO_Preamble use record
      Handle  at 0 range  0 .. 15;
      Length  at 0 range 16 .. 23;
   end record;

   -- function Preamble_Size (Packet_Type : HCI_Packet_Type) return Storage_Count;


   type USB_RX_State is record
      In_Progress  : Boolean := False;
      Expected_Len : Storage_Count := 0;
      Received_Len : Storage_Count := 0;
      Data         : aliased Storage_Array (1 .. 2048) := (others => 0);
   end record;
   
   procedure USB_To_HCI;
   procedure Status;
   procedure HCI_To_USB;
   -- task HCI_To_USB
   --    with CPU => 2;



   BT_USB_Serial : aliased USB.Device.Serial.Default_Serial_Class
      (TX_Buffer_Size => 256,
       RX_Buffer_Size => 256);

end Bluetooth;