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

module pipemult
  #(parameter in_width = 32,
    parameter address_width = 6)
(
  input clk1,
  input pllreset,
  input wren,
  input [in_width-1:0] dataa, datab,
  input [address_width-1:0] rdaddress, wraddress,
  output [15:0] pipemult_out_p, pipemult_out_n,
  output pipemult_out_clk_p, pipemult_out_clk_n,
  output coreclock_out
);


//  wire coreclk;
  wire plllocked;
  wire wren_sig;
  wire [in_width-1:0] dataa_sig, datab_sig;
  wire [address_width-1:0] rdaddress_sig, wraddress_sig;
  wire [(2*in_width)-1:0] mult_to_ram, mult_to_ram_sig;
  wire [(2*in_width)-1:0] ram_out, ram_out_sig;
  reg [address_width-1:0] rdaddress_reg, wraddress_reg;
  reg [in_width-1:0] dataa_reg, datab_reg;
  reg wren_reg;

  localparam incycles = 5;
  localparam intcycles = 5;
  localparam outcycles = 5;

  always @ (posedge clk1) begin
    dataa_reg <= dataa;
    datab_reg <= datab;
    wren_reg <= wren;
    rdaddress_reg <= rdaddress;
    wraddress_reg <= wraddress;
  end

  hyperpipe # (
      .CYCLES  (incycles),
      .WIDTH   (in_width)
  ) hp_dataa_in (
      .clk      (clk1),
      .din      (dataa_reg),
      .dout     (dataa_sig)
  );

  hyperpipe # (
    .CYCLES  (incycles),
    .WIDTH   (in_width)
  ) hp_datab_in (
    .clk      (clk1),
    .din      (datab_reg),
    .dout     (datab_sig)
  );


// Insert multiplier instantiation here
  mult mult_inst (
    .dataa  (dataa_sig),   //  mult_input.dataa
    .datab  (datab_sig),   //            .datab
    .clock  (clk1),        //            .clock
    .result (mult_to_ram)  // mult_output.resultram_out
  );

  hyperpipe # (
    .CYCLES  (intcycles),
    .WIDTH   (2*in_width)
  ) hp_int (
    .clk      (clk1),
    .din      (mult_to_ram),
    .dout     (mult_to_ram_sig)
  );

  hyperpipe # (
    .CYCLES  (2+incycles+intcycles), // includes # of cycles within MULT IP
    .WIDTH   (1+(2*address_width))
  ) hp_ram_inputs (
    .clk      (clk1),
    .din      ({wren_reg,rdaddress_reg,wraddress_reg}),
    .dout     ({wren_sig,rdaddress_sig,wraddress_sig})
  );  


  ram ram_inst (
    .data      (mult_to_ram_sig), //   input,  width = 64,      data.datain
    .q         (ram_out),         //  output,  width = 64,         q.dataout
    .wraddress (wraddress_sig),   //   input,   width = 6, wraddress.wraddress
    .rdaddress (rdaddress_sig),   //   input,   width = 6, rdaddress.rdaddress
    .wren      (wren_sig),        //   input,   width = 1,      wren.wren
    .clock     (clk1)             //   input,   width = 1,     clock.clk
  );

  hyperpipe # (
    .CYCLES  (outcycles),
    .WIDTH   (2*in_width)
  ) hp_out (
    .clk      (clk1),
    .din      (ram_out),
    .dout     (ram_out_sig)
  );
   
  lvds lvds_inst (
    .inclock        (clk1),                //   input,   width = 1,      inclock.export
    .pll_areset     (pllreset),            //   input,   width = 1,   pll_areset.export
    .coreclock      (coreclock_out),       //  output,   width = 1,     coreclock.export
    .pll_locked     (plllocked),           //  output,   width = 1,   pll_locked.export
    .tx_in          (ram_out_sig),         //   input,  width = 64,        tx_in.export
    .tx_out_p       (pipemult_out_p),      //  output,   width = 8,       tx_out.export
    .tx_out_n       (pipemult_out_n),      //  output,   width = 8,       tx_out.export
    .tx_outclock_p  (pipemult_out_clk_p),  //  output,   width = 1,  tx_outclock.export
    .tx_outclock_n  (pipemult_out_clk_n)   //  output,   width = 1,  tx_outclock.export
  );


endmodule
