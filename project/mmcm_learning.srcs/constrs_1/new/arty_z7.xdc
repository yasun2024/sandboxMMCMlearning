# ========================================
# Arty Z7-10
# MMCM Learning - Lesson 1
# ========================================

#125 MHz onboard oscillator
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports clk_125mhz]

#BTN0 - active high MMCM reset
set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports reset]

#LED0 - MMCM locked indicator
set_property -dict {PACKAGE_PIN R14 IOSTANDARD LVCMOS33} [get_ports led_locked]

# Pmod JA pin 1 -reference clock
set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports clk_fixed]

# Pmod JA pin 2 -phase shifted clock
set_property -dict {PACKAGE_PIN Y19 IOSTANDARD LVCMOS33} [get_ports clk_shifted]

# Output electrical characteristics
set_property DRIVE 8 [get_ports {clk_fixed clk_shifted}]
set_property SLEW SLOW [get_ports {clk_fixed clk_shifted}]