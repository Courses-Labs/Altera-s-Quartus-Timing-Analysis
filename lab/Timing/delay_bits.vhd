--------------------------------------------------------------------------------
-- Copyright (C) 2018-2024 Intel Corporation
--
-- This code and the related documents are Intel copyrighted materials, and
-- your use of them is governed by the express license under which they were
-- provided to you ("License"). Unless the License provides otherwise, you may
-- not use, modify, copy, publish, distribute, disclose or transmit this
-- code or the related documents without Intel's prior written permission.
--
-- This code and the related documents are provided as is, with no express
-- or implied warranties, other than those that are expressly stated in the
-- License.
--
--------------------------------------------------------------------------------

library ieee, altera_mf;
use ieee.std_logic_1164.all;
use altera_mf.altera_mf_components.all;

entity delay_bits is
  generic (DELAY_LENGTH : integer := 20);
   port (
     in_delay  : in  std_logic;
     out_delay : out std_logic);
end entity;

architecture delay_bits_arch of delay_bits is

  signal delay_nets : std_logic_vector(DELAY_LENGTH downto 0);
  attribute preserve: boolean;
  attribute preserve of delay_nets : signal is true;

begin

  delay_nets(0) <= in_delay;
  out_delay     <= delay_nets(DELAY_LENGTH);

  generate_lcells: for i in 0 to DELAY_LENGTH-1 generate
    lcell_inst : lcell
      port map (
        a_in => delay_nets(i),
        a_out => delay_nets(i+1));
  end generate generate_lcells;


end architecture delay_bits_arch;
