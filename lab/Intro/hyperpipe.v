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

(* altera_attribute = "-name AUTO_SHIFT_REGISTER_RECOGNITION off" *) 
module hyperpipe #(parameter CYCLES = 1, parameter WIDTH = 1)
(
  input clk,
  input [WIDTH-1:0] din,
  output [WIDTH-1:0] dout
);

  generate if (CYCLES==0) begin : GEN_COMB_INPUT
    assign dout = din;
    end else begin : GEN_REG_INPUT
      integer i;
      reg [WIDTH-1:0] R_data [CYCLES-1:0];
        
      always @ (posedge clk) begin
        R_data[0] <= din;
        for(i = 1; i < CYCLES; i = i + 1)
          R_data[i] <= R_data[i-1];
      end
      assign dout = R_data[CYCLES-1];
    end
  endgenerate

endmodule
