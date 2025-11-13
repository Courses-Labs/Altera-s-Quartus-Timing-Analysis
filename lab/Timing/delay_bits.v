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

module delay_bits #(parameter DELAY_LENGTH = 20) (
  input in_delay,
  output out_delay
);


(* preserve *) wire [DELAY_LENGTH:0] delay_nets;

  assign delay_nets[0] = in_delay;
  assign out_delay = delay_nets[DELAY_LENGTH];

  genvar i;
  generate
    for (i=0; i<DELAY_LENGTH; i=i+1) begin : generate_lcells
      lcell lcell_inst (.in1(delay_nets[i]), .out(delay_nets[i+1]));
    end
  endgenerate

endmodule
