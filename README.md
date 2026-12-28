# FPGA Tamagotchi

A Verilog virtual pet for the Spartan-7 XC7S75 (xc7s75fgga484-1). Hunger and sleep levels drive the pet's mood on the LCD. LEDs and the seven-segment display show the selected level.

## Controls

| Input | Action |
| --- | --- |
| btnC | Reset |
| btnU | Feed |
| btnD | Rest |
| sw1 | Select hunger (low) or sleep (high) |

## Build and program

Open **tamogochi_with_lcd.xpr** in Vivado 2020.1. The top module is **top_tamagotchi** in top.v. The design assumes a 50 MHz clock. Check the device and pins.xdc against your board before programming.

Run synthesis, implementation and Generate Bitstream. In Hardware Manager, connect to the matching target and select Program Device. The original December 9, 2025 build is included as **bitstream/top_tamagotchi.bit**.

SHA-256 of the original bitstream is `28b17fa0a5585dfaf89322997dfad054c8ec267f43c13f4d31e8a6be68f3461b`.

The legacy folder preserves three earlier Verilog files excluded from the Vivado build.
