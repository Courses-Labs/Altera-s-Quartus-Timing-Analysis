/*******************************************************************************
* Copyright (C) 2018-2024 Intel Corporation
*
* This code and the related documents are Intel copyrighted materials, and
* your use of them is governed by the express license under which they were
* provided to you ("License"). Unless the License provides otherwise, you may
* not use, modify, copy, publish, distribute, disclose or transmit this
* code or the related documents without Intel's prior written permission.
*
* This code and the related documents are provided as is, with no express
* or implied warranties, other than those that are expressly stated in the
* License.
*
*******************************************************************************/

module delay_bus (
  input[7:0]  in_delay,
  output[7:0] out_delay
);

  genvar i;
  generate
    for (i=0; i<8; i=i+1) begin : generate_lcells
      delay_bits delay_bits_inst (.in_delay(in_delay[i]), .out_delay(out_delay[i]));
    end
  endgenerate

endmodule
