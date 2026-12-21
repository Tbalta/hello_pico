with Interfaces; use Interfaces;
with Interfaces.C; use Interfaces.C;
with System;

package CY43_Port is
   pragma Elaborate_Body;


   procedure cyw43_spi_gpio_setup;
   pragma Export (C, cyw43_spi_gpio_setup, "cyw43_spi_gpio_setup");

   procedure cyw43_spi_reset;
   pragma Export (C, cyw43_spi_reset, "cyw43_spi_reset");

   function cyw43_spi_init(Self : System.Address) return int;
   pragma Export (C, cyw43_spi_init, "cyw43_spi_init");

   function cyw43_spi_transfer (
      Self : System.Address;
      TX : System.Address;
      TX_Len : size_t;
      RX : System.Address;
      RX_Len : size_t) return int;
   pragma Export (C, cyw43_spi_transfer, "cyw43_spi_transfer");
   procedure Init_Driver;


   procedure cyw43_delay_ms (MS : Integer);
   pragma Export (C, cyw43_delay_ms, "cyw43_delay_ms");
   procedure cyw43_delay_us (US : Integer);
   pragma Export (C, cyw43_delay_us, "cyw43_delay_us");
private
end CY43_Port;