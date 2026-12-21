pragma Ada_2012;

pragma Style_Checks (Off);
pragma Warnings (Off, "-gnatwu");

with Interfaces.C; use Interfaces.C;
with System;

package cyw43_internal_h is

   BUS_FUNCTION : constant := (0);  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:17
   BACKPLANE_FUNCTION : constant := (1);  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:18
   WLAN_FUNCTION : constant := (2);  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:19

  -- * This file is part of the cyw43-driver
  -- *
  -- * Copyright (C) 2019-2026 George Robotics Pty Ltd
  -- *
  -- * SPDX-License-Identifier: MIT
  --  

  --*
  -- * \internal
  -- * \file
  -- 

   type anon_array975 is array (0 .. 2047) of aliased int;
   type anon_array977 is array (0 .. 35) of aliased int;
   type u_cyw43_int_t is record
      cb_data : System.Address;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:22
      startup_t0 : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:24
      cur_backplane_window : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:25
      wwd_sdpcm_packet_transmit_sequence_number : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:26
      wwd_sdpcm_last_bus_data_credit : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:27
      wlan_flow_control : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:28
      wwd_sdpcm_requested_ioctl_id : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:29
      bus_is_up : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:30
      had_successful_packet : aliased int;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:31
      spid_buf : aliased anon_array975;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:35
      last_ssid_joined : aliased anon_array977;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:37
      bus_data : System.Address;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:39
   end record
   with Convention => C_Pass_By_Copy;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:21

  -- Must be before spid_buf
  -- private info for the bus implementation
   subtype cyw43_int_t is u_cyw43_int_t;  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_internal.h:40

  -- Read/write a number of bytes.
  -- These return 0 on success, <0 errno code on error.
  -- Read a single register.
  -- These return 0 on success, <0 errno code on error.
  -- TODO: cyw43_read_reg_u32 cannot return <0 on error with 32-bit return type.
  -- Write a single register.
  -- These return 0 on success, <0 errno code on error.
end cyw43_internal_h;

pragma Style_Checks (On);
pragma Warnings (On, "-gnatwu");
