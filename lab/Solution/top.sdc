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


##**************************************************************
## Create Clock
##**************************************************************
#
#create_clock -name {u0|iopll_0_refclk} -period 10.000 -waveform { 0.000 5.000 } [get_ports {clk_in}]
#
#
##**************************************************************
## Create Generated Clock
##**************************************************************
#
#create_generated_clock -name {u0|iopll_0|tennm_ph2_iopll|ref_clk0} -source [get_ports {clk_in}] -master_clock {u0|iopll_0_refclk} [get_pins {u0|iopll_0|tennm_ph2_iopll|ref_clk0}]
#create_generated_clock -name {u0|iopll_0_n_cnt_clk} -source [get_pins {u0|iopll_0|tennm_ph2_iopll|ref_clk0}] -duty_cycle 50/1 -multiply_by 1 -master_clock {u0|iopll_0|tennm_ph2_iopll|ref_clk0} [get_registers {u0|iopll_0|tennm_ph2_iopll~ncntr_reg}]
#create_generated_clock -name {u0|iopll_0_m_cnt_clk} -source [get_pins {u0|iopll_0|tennm_ph2_iopll|ref_clk0}] -duty_cycle 50/1 -multiply_by 1 -divide_by 24 -master_clock {u0|iopll_0|tennm_ph2_iopll|ref_clk0} [get_registers {u0|iopll_0|tennm_ph2_iopll~mcntr_reg}]
#create_generated_clock -name {u0|iopll_0_clk_x1} -source [get_pins {u0|iopll_0|tennm_ph2_iopll|ref_clk0}] -duty_cycle 50/1 -multiply_by 24 -divide_by 24 -master_clock {u0|iopll_0|tennm_ph2_iopll|ref_clk0} [get_pins {u0|iopll_0|tennm_ph2_iopll|out_clk[0]}]
#create_generated_clock -name {u0|iopll_0_clk_x2} -source [get_pins {u0|iopll_0|tennm_ph2_iopll|ref_clk0}] -duty_cycle 50/1 -multiply_by 24 -divide_by 12 -master_clock {u0|iopll_0|tennm_ph2_iopll|ref_clk0} [get_pins {u0|iopll_0|tennm_ph2_iopll|out_clk[1]}]

# Create a 10 ns virtual clock for the inputs
create_clock -name {clk_in_vir} -period 10.000  

# Create a 10 ns virtual clock for the outputs
create_clock -name {clk_out_vir} -period 10.000

#  Constrain all input data ports
set data_trace_min   0.35
set data_trace_max   0.6
set clk_skew_min   -0.35
set clk_skew_max    0.35
set ext_tco_min     0.7
set ext_tco_max     2.1
set_input_delay -clock {clk_in_vir} -max [expr $data_trace_max - $clk_skew_min + $ext_tco_max]  [get_ports {din*}]
set_input_delay -clock {clk_in_vir} -min [expr $data_trace_min - $clk_skew_max + $ext_tco_min]  [get_ports {din*}]

# Constrain all output data ports
set Th   1.0
set Tsu  1.0
set_output_delay -clock { clk_out_vir } -max [expr $data_trace_max - $clk_skew_min + $Tsu] [get_ports {multout_ab*}]
set_output_delay -clock { clk_out_vir } -min [expr $data_trace_min - $clk_skew_max - $Th] [get_ports {multout_ab*}]
set_output_delay -clock { clk_out_vir } -max [expr $data_trace_max - $clk_skew_min + $Tsu] -clock_fall [get_ports {multout_xy*}]
set_output_delay -clock { clk_out_vir } -min [expr $data_trace_min - $clk_skew_max - $Th] -clock_fall [get_ports {multout_xy*}]

# Cut the asynchronous reset input with a false path exception
set_false_path -from [get_ports {reset}]
 
# Use a setup multicycle constraint to correct internal failing paths
set_multicycle_path -from [get_cells {din_x_reg2* din_y_reg2*}] -setup -end 2

# Set a hold multicycle constraint to correct internal failing paths
set_multicycle_path -from [get_cells {din_x_reg2* din_y_reg2*}] -hold -end 1
