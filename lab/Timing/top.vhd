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
---------------------------------------------
-- Mux Select Logic runs off the X2 clock.
-- The mux_sel will be high when the clk_x1
-- is high. The reset is synchronized to the
-- clk_x1 domain.  Since clk_x1 and clk_x2
-- are related, the recovery and removal are
-- are properly analyzed even though there
-- isn't a synchronizer into the clk_x2 domain
---------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
  port (
    clk_in, reset              : in std_logic;
    din_a, din_b, din_x, din_y : in std_logic_vector(7 downto 0);
    multout_ab, multout_xy     : out std_logic_vector(15 downto 0));
end entity;

architecture top_arch of top is

  component main_pll is
    port (
      refclk   : in  std_logic;  -- clk
      locked   : out std_logic;  -- export
      rst      : in  std_logic;  -- reset
      outclk_0 : out std_logic;  -- clk
      outclk_1 : out std_logic); -- clk
  end component main_pll;

  component delay_bus is
    port (
      in_delay  : in  std_logic_vector (7 downto 0);
      out_delay : out std_logic_vector (7 downto 0));
  end component;

  signal aclr, locked, clk_x1, clk_x2, mux_sel : std_logic;
  signal rst_sync               : std_logic_vector(1 downto 0);
  signal din_y_delayed_reg2     : std_logic_vector(7 downto 0);
  signal result_m1, result_m2   : std_logic_vector(7 downto 0);
  signal dataa_reg1, dataa_reg2 : std_logic_vector(7 downto 0);
  signal datab_reg1, datab_reg2 : std_logic_vector(7 downto 0);
  signal din_a_reg1, din_a_reg2 : std_logic_vector(7 downto 0);
  signal din_b_reg1, din_b_reg2 : std_logic_vector(7 downto 0);
  signal din_x_reg1, din_x_reg2 : std_logic_vector(7 downto 0);
  signal din_y_reg1, din_y_reg2 : std_logic_vector(7 downto 0);
  signal result                 : std_logic_vector(15 downto 0);

begin

-- Synchronize the reset signal coming in
  process (clk_x1, reset) begin
    if (reset = '1') then
      rst_sync <= "11";
    elsif (clk_x1'event and clk_x1 = '1') then
      if (locked = '1') then
        rst_sync(0) <= '0';
        rst_sync(1) <= rst_sync(0);
      end if;
    end if;
  end process;

  aclr <= rst_sync(1);
--------

-- Input and output registers
  process (clk_x1, aclr) begin
    if (aclr = '1') then
      din_a_reg1 <= (others => '0'); din_a_reg2 <= (others => '0');
      din_b_reg1 <= (others => '0'); din_b_reg2 <= (others => '0');
      din_x_reg1 <= (others => '0'); din_x_reg2 <= (others => '0');
      din_y_reg1 <= (others => '0'); din_y_reg2 <= (others => '0');
      multout_ab <= (others => '0');
    elsif (clk_x1'event and clk_x1 = '1') then
      din_a_reg1 <= din_a;      din_b_reg1 <= din_b;
      din_x_reg1 <= din_x;      din_y_reg1 <= din_y;
      din_a_reg2 <= din_a_reg1; din_b_reg2 <= din_b_reg1;
      din_x_reg2 <= din_x_reg1; din_y_reg2 <= din_y_reg1;
      multout_ab <= result;
    end if;
  end process;

  process (clk_x1, aclr) begin
    if (aclr = '1') then
      multout_xy <= (others => '0');
    elsif (clk_x1'event and clk_x1 = '0') then --inverted clk_x1
      multout_xy <= result;
    end if;
  end process;
--------

-- Create mux_sel
  process (clk_x2, aclr) begin
    if (aclr = '1') then
      mux_sel <= '0';
    elsif (clk_x2'event and clk_x2 = '1') then
      mux_sel <= NOT mux_sel;
    end if;
  end process;
--------

-- Create the mux's
  process (mux_sel, din_a_reg2, din_b_reg2, din_x_reg2, din_y_delayed_reg2) begin
    if (mux_sel = '1') then
      result_m1 <= din_x_reg2;
      result_m2 <= din_y_delayed_reg2;
    else
      result_m1 <= din_a_reg2;
      result_m2 <= din_b_reg2;
    end if;
  end process;
--------

-- Create the multiplier
  process (clk_x2) begin
    if (clk_x2'event and clk_x2 = '1') then
      dataa_reg1 <= result_m1;
      datab_reg1 <= result_m2;
      dataa_reg2 <= dataa_reg1;
      datab_reg2 <= datab_reg1;
      result <= std_logic_vector(unsigned(dataa_reg2) * unsigned(datab_reg2));
    end if;
  end process;
--------

-- PLL IP
  u0: main_pll
    port map (
      refclk   => clk_in,
      locked   => locked,
      rst      => reset,
      outclk_0 => clk_x1,
      outclk_1 => clk_x2);
--------

-- delay block
  u1: delay_bus
    port map (
      in_delay  => din_y_reg2,
      out_delay => din_y_delayed_reg2);
--------

end architecture top_arch;
