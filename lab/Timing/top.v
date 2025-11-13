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

/********************************************
* Mux Select Logic runs off the X2 clock.
* The mux_sel will be high when the clk_x1
* is high. The reset is synchronized to the
* clk_x1 domain.  Since clk_x1 and clk_x2
* are related, the recovery and removal are
* are properly analyzed even though there
* isn't a synchronizer into the clk_x2 domain
********************************************/

module top (
  input clk_in, reset,
  input[7:0] din_a, din_b, din_x, din_y,
  output reg[15:0] multout_ab, multout_xy
);

  wire aclr, locked, clk_x1, clk_x2;
  wire [7:0] din_y_delayed_reg2;

  reg mux_sel;
  reg[1:0] rst_sync;
  reg[7:0] result_m1, result_m2;
  reg[7:0] dataa_reg1, dataa_reg2;
  reg[7:0] datab_reg1, datab_reg2;
  reg[7:0] din_a_reg1, din_a_reg2;
  reg[7:0] din_b_reg1, din_b_reg2;
  reg[7:0] din_x_reg1, din_x_reg2;
  reg[7:0] din_y_reg1, din_y_reg2;
  reg[15:0] result;

// Synchronize the reset signal coming in
  always @(posedge clk_x1, posedge reset) begin
    if (reset) rst_sync <= 2'd3;
    else begin
      if (locked) begin
        rst_sync[0] <= 0;
        rst_sync[1] <= rst_sync[0];
      end
    end
  end

  assign aclr = rst_sync[1];
////////

// Input and output registers
  always @(posedge clk_x1, posedge aclr) begin
    if (aclr) begin
      din_a_reg1 <= 16'd0; din_a_reg2 <= 16'd0;
      din_b_reg1 <= 16'd0; din_b_reg2 <= 16'd0;
      din_x_reg1 <= 16'd0; din_x_reg2 <= 16'd0;
      din_y_reg1 <= 16'd0; din_y_reg2 <= 16'd0;
      multout_ab <= 16'd0;
    end else begin
      din_a_reg1 <= din_a;      din_b_reg1 <= din_b;
      din_x_reg1 <= din_x;      din_y_reg1 <= din_y;
      din_a_reg2 <= din_a_reg1; din_b_reg2 <= din_b_reg1;
      din_x_reg2 <= din_x_reg1; din_y_reg2 <= din_y_reg1;
      multout_ab <= result;
    end
  end

  always @(negedge clk_x1, posedge aclr)  //inverted clk_x1
    if (aclr) multout_xy <= 16'd0;
    else multout_xy <= result;
////////

// Create mux_sel
  always @(posedge clk_x2, posedge aclr)
    if (aclr) mux_sel <= 0;
    else mux_sel <= ~mux_sel;
////////

// Create the mux's
  always @* begin
    if (mux_sel) begin
      result_m1 = din_x_reg2;
      result_m2 = din_y_delayed_reg2;
    end else begin
      result_m1 = din_a_reg2;
      result_m2 = din_b_reg2;
    end
  end
////////

// Create the multiplier
  always @(posedge clk_x2) begin
    dataa_reg1 <= result_m1;
    datab_reg1 <= result_m2;
    dataa_reg2 <= dataa_reg1;
    datab_reg2 <= datab_reg1;
    result <= dataa_reg2 * datab_reg2;
  end
////////

// PLL IP
  main_pll u0 (
    .refclk   (clk_in), //   input,  width = 1,  refclk.clk
    .locked   (locked), //  output,  width = 1,  locked.export
    .rst      (reset),  //   input,  width = 1,   reset.reset
    .outclk_0 (clk_x1), //  output,  width = 1, outclk0.clk
    .outclk_1 (clk_x2)  //  output,  width = 1, outclk1.clk
  );
////////

// delay block
  delay_bus u1 (
    .in_delay(din_y_reg2),
    .out_delay(din_y_delayed_reg2)
  );
////////

endmodule
