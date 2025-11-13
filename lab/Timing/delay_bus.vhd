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

library ieee;
use ieee.std_logic_1164.all;

entity delay_bus is
  port (
    in_delay  : in  std_logic_vector (7 downto 0);
    out_delay : out std_logic_vector (7 downto 0));
end entity;

architecture delay_bus_arch of delay_bus is

  component delay_bits is
    port (
      in_delay  : in  std_logic;
      out_delay : out std_logic);
  end component delay_bits;

begin

  generate_lcells: for i in 0 to 7 generate
    delay_bits_inst : delay_bits
      port map (
        in_delay => in_delay(i),
        out_delay => out_delay(i));
  end generate generate_lcells;


end architecture delay_bus_arch;
