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


set_false_path -from [get_ports {pllreset}] -to [get_keepers -no_duplicates {lvds_inst|*|reset_reg[*]}]
