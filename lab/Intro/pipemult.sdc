################################################################################
# Copyright (C) 2018-2024 Intel Corporation
#
# This code and the related documents are Intel copyrighted materials, and
# your use of them is governed by the express license under which they were
# provided to you ("License"). Unless the License provides otherwise, you may
# not use, modify, copy, publish, distribute, disclose or transmit this
# code or the related documents without Intel's prior written permission.
#
# This code and the related documents are provided as is, with no express
# or implied warranties, other than those that are expressly stated in the
# License.
#
################################################################################


# Create a base input clock into the FPGA

create_clock -period 125MHz -name clk1 [get_ports {clk1}]

# Create virtual clocks that clock the external devices that drive into the 
# FPGA inputs and are driven by the FPGA outputs for use with I/O timing

create_clock -period 125MHz -name clk1_in_virt

# Specify external delays on the FPGA inputs

set_input_delay -clock { clk1_in_virt } -max 1 [get_ports data*]
set_input_delay -clock { clk1_in_virt } -min .5 [get_ports data*]
set_input_delay -clock { clk1_in_virt } -max 1 [get_ports {rdaddress* wraddress*}]
set_input_delay -clock { clk1_in_virt } -min .5 [get_ports {rdaddress* wraddress*}]
set_input_delay -clock { clk1_in_virt } -max 1 [get_ports {wren}]
set_input_delay -clock { clk1_in_virt } -min 0.5 [get_ports {wren}]
#
## Create clock on output TX interface
#
create_clock -period 500MHz -name pipemult_out_clk_p [get_ports {pipemult_out_clk_p}]
create_clock -period 500MHz -name pipemult_out_clk_n -waveform {1.0 2.0} [get_ports {pipemult_out_clk_n}]

# Create the output core clock

create_clock -period 125MHz -name coreclock_out [get_ports {coreclock_out}]
