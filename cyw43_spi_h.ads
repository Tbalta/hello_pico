pragma Ada_2012;

pragma Style_Checks (Off);
pragma Warnings (Off, "-gnatwu");

with Interfaces.C; use Interfaces.C;

package cyw43_spi_h is

   TEST_PATTERN : constant := 16#FEEDBEAD#;  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:18
   --  unsupported macro: SPI_BUS_CONTROL ((uint32_t)0x0000)
   --  unsupported macro: SPI_RESPONSE_DELAY ((uint32_t)0x0001)
   --  unsupported macro: SPI_STATUS_ENABLE ((uint32_t)0x0002)
   --  unsupported macro: SPI_RESET_BP ((uint32_t)0x0003)
   --  unsupported macro: SPI_INTERRUPT_REGISTER ((uint32_t)0x0004)
   --  unsupported macro: SPI_INTERRUPT_ENABLE_REGISTER ((uint32_t)0x0006)
   --  unsupported macro: SPI_STATUS_REGISTER ((uint32_t)0x0008)
   --  unsupported macro: SPI_FUNCTION1_INFO ((uint32_t)0x000C)
   --  unsupported macro: SPI_FUNCTION2_INFO ((uint32_t)0x000E)
   --  unsupported macro: SPI_FUNCTION3_INFO ((uint32_t)0x0010)
   --  unsupported macro: SPI_READ_TEST_REGISTER ((uint32_t)0x0014)
   --  unsupported macro: SPI_RESP_DELAY_F0 ((uint32_t)0x001c)
   --  unsupported macro: SPI_RESP_DELAY_F1 ((uint32_t)0x001d)
   --  unsupported macro: SPI_RESP_DELAY_F2 ((uint32_t)0x001e)
   --  unsupported macro: SPI_RESP_DELAY_F3 ((uint32_t)0x001f)

   SPI_FUNCTIONX_ENABLED : constant := (2 ** 0);  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:38
   SPI_FUNCTIONX_READY : constant := (2 ** 1);  --  alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:39
   --  unsupported macro: WORD_LENGTH_32 ((uint32_t)0x01)
   --  unsupported macro: ENDIAN_BIG ((uint32_t)0x02)
   --  unsupported macro: CLOCK_PHASE ((uint32_t)0x04)
   --  unsupported macro: CLOCK_POLARITY ((uint32_t)0x08)
   --  unsupported macro: HIGH_SPEED_MODE ((uint32_t)0x10)
   --  unsupported macro: INTERRUPT_POLARITY_HIGH ((uint32_t)0x20)
   --  unsupported macro: WAKE_UP ((uint32_t)0x80)
   --  unsupported macro: STATUS_ENABLE ((uint32_t)0x01)
   --  unsupported macro: INTR_WITH_STATUS ((uint32_t)0x02)
   --  unsupported macro: RESP_DELAY_ALL ((uint32_t)0x04)
   --  unsupported macro: DWORD_PKT_LEN_EN ((uint32_t)0x08)
   --  unsupported macro: CMD_ERR_CHK_EN ((uint32_t)0x20)
   --  unsupported macro: DATA_ERR_CHK_EN ((uint32_t)0x40)
   --  unsupported macro: DATA_UNAVAILABLE ((uint32_t)0x0001)
   --  unsupported macro: F2_F3_FIFO_RD_UNDERFLOW ((uint32_t)0x0002)
   --  unsupported macro: F2_F3_FIFO_WR_OVERFLOW ((uint32_t)0x0004)
   --  unsupported macro: COMMAND_ERROR ((uint32_t)0x0008)
   --  unsupported macro: DATA_ERROR ((uint32_t)0x0010)
   --  unsupported macro: F2_PACKET_AVAILABLE ((uint32_t)0x0020)
   --  unsupported macro: F3_PACKET_AVAILABLE ((uint32_t)0x0040)
   --  unsupported macro: F1_OVERFLOW ((uint32_t)0x0080)
   --  unsupported macro: GSPI_PACKET_AVAILABLE ((uint32_t)0x0100)
   --  unsupported macro: MISC_INTR1 ((uint32_t)0x0200)
   --  unsupported macro: MISC_INTR2 ((uint32_t)0x0400)
   --  unsupported macro: MISC_INTR3 ((uint32_t)0x0800)
   --  unsupported macro: MISC_INTR4 ((uint32_t)0x1000)
   --  unsupported macro: F1_INTR ((uint32_t)0x2000)
   --  unsupported macro: F2_INTR ((uint32_t)0x4000)
   --  unsupported macro: F3_INTR ((uint32_t)0x8000)
   --  unsupported macro: BUS_OVERFLOW_UNDERFLOW (F1_OVERFLOW | F2_F3_FIFO_RD_UNDERFLOW | F2_F3_FIFO_WR_OVERFLOW)
   --  unsupported macro: STATUS_DATA_NOT_AVAILABLE ((uint32_t)0x00000001)
   --  unsupported macro: STATUS_UNDERFLOW ((uint32_t)0x00000002)
   --  unsupported macro: STATUS_OVERFLOW ((uint32_t)0x00000004)
   --  unsupported macro: STATUS_F2_INTR ((uint32_t)0x00000008)
   --  unsupported macro: STATUS_F3_INTR ((uint32_t)0x00000010)
   --  unsupported macro: STATUS_F2_RX_READY ((uint32_t)0x00000020)
   --  unsupported macro: STATUS_F3_RX_READY ((uint32_t)0x00000040)
   --  unsupported macro: STATUS_HOST_CMD_DATA_ERR ((uint32_t)0x00000080)
   --  unsupported macro: STATUS_F2_PKT_AVAILABLE ((uint32_t)0x00000100)
   --  unsupported macro: STATUS_F2_PKT_LEN_MASK ((uint32_t)0x000FFE00)
   --  unsupported macro: STATUS_F2_PKT_LEN_SHIFT ((uint32_t)9)
   --  unsupported macro: STATUS_F3_PKT_AVAILABLE ((uint32_t)0x00100000)
   --  unsupported macro: STATUS_F3_PKT_LEN_MASK ((uint32_t)0xFFE00000)
   --  unsupported macro: STATUS_F3_PKT_LEN_SHIFT ((uint32_t)21)
   --  unsupported macro: SPI_FRAME_CONTROL ((uint32_t)0x1000D)

  -- * This file is part of the cyw43-driver
  -- *
  -- * Copyright (C) 2019-2026 George Robotics Pty Ltd
  -- *
  -- * SPDX-License-Identifier: MIT
  --  

  --*
  -- * \file
  -- * \brief CYW43 SPI API
  -- 

  -- Test register value
  -- Register addresses
  -- SPI_FUNCTIONX_BITS
  -- SPI_BUS_CONTROL Bits
  -- SPI_STATUS_ENABLE bits
  -- SPI_INTERRUPT_REGISTER and SPI_INTERRUPT_ENABLE_REGISTER bits
  -- SPI_STATUS_REGISTER bits
  -- Read and write before switching to 32bit mode
   write_reg_u32_swap : aliased int  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:98
   with Import => True, 
        Convention => C, 
        External_Name => "write_reg_u32_swap";

  -- These must be provided by a port, if the SPI bus interface is used.
   cyw43_spi_init : aliased int  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:101
   with Import => True, 
        Convention => C, 
        External_Name => "cyw43_spi_init";

   procedure cyw43_spi_gpio_setup  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:103
   with Import => True, 
        Convention => CPP, 
        External_Name => "_Z20cyw43_spi_gpio_setupv";

   procedure cyw43_spi_reset  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:104
   with Import => True, 
        Convention => CPP, 
        External_Name => "_Z15cyw43_spi_resetv";

   cyw43_spi_transfer : aliased int  -- alire/cache/pins/cyw43/third_party/cyw43-driver/src/cyw43_spi.h:106
   with Import => True, 
        Convention => C, 
        External_Name => "cyw43_spi_transfer";

end cyw43_spi_h;

pragma Style_Checks (On);
pragma Warnings (On, "-gnatwu");
