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

entity pipemult is
  generic (
     IN_WIDTH      : integer := 32;
     ADDRESS_WIDTH : integer := 6);
   port (
     clk1, pllreset, wren           : in std_logic;
     dataa, datab                   : in std_logic_vector (IN_WIDTH - 1 downto 0);
     rdaddress, wraddress           : in std_logic_vector (ADDRESS_WIDTH - 1 downto 0);
     pipemult_out_p, pipemult_out_n : out std_logic_vector (15 downto 0);
     pipemult_out_clk_p             : out std_logic;
     pipemult_out_clk_n             : out std_logic;
     coreclock_out                  : out std_logic);
end entity;

architecture pipemult_arch of pipemult is

  constant INCYCLES  : integer := 5;
  constant INTCYCLES : integer := 5;
  constant OUTCYCLES : integer := 5;

  signal plllocked, wren_sig, wren_reg              : std_logic;
  signal dataa_sig, datab_sig, dataa_reg, datab_reg : std_logic_vector(IN_WIDTH - 1 downto 0);
  signal rdaddress_sig, rdaddress_reg               : std_logic_vector(ADDRESS_WIDTH - 1 downto 0);
  signal wraddress_sig, wraddress_reg               : std_logic_vector(ADDRESS_WIDTH - 1 downto 0);
  signal mult_to_ram, mult_to_ram_sig               : std_logic_vector(2*IN_WIDTH - 1 downto 0);
  signal ram_out, ram_out_sig                       : std_logic_vector(2*IN_WIDTH - 1 downto 0);
  signal hp_din_ram, hp_dout_ram                    : std_logic_vector(2*ADDRESS_WIDTH downto 0);

  component hyperpipe is
    generic (CYCLES, WIDTH : integer);
    port (
      clk  : in std_logic;
      din  : in std_logic_vector (WIDTH - 1 downto 0);
      dout : out std_logic_vector (WIDTH - 1 downto 0));
  end component hyperpipe;

  component ram is
    port (
      data      : in  std_logic_vector(63 downto 0); -- datain
      q         : out std_logic_vector(63 downto 0); -- dataout
      wraddress : in  std_logic_vector(5 downto 0);  -- wraddress
      rdaddress : in  std_logic_vector(5 downto 0);  -- rdaddress
      wren      : in  std_logic;                     -- wren
      clock     : in  std_logic);                    -- clk
  end component ram;

  component lvds is
    port (
      inclock       : in  std_logic;                     -- export
      pll_areset    : in  std_logic;                     -- export
      coreclock     : out std_logic;                     -- export
      pll_locked    : out std_logic;                     -- export
      tx_in         : in  std_logic_vector(63 downto 0); -- export
      tx_out_p      : out std_logic_vector(15 downto 0); -- export
      tx_out_n      : out std_logic_vector(15 downto 0); -- export
      tx_outclock_p : out std_logic;                     -- export
      tx_outclock_n : out std_logic);                    -- export
  end component lvds;

  component mult is
    port (
      dataa  : in  std_logic_vector(31 downto 0); -- dataa
      result : out std_logic_vector(63 downto 0); -- result
      datab  : in  std_logic_vector(31 downto 0); -- datab
      clock  : in  std_logic);                    -- clk
  end component mult;

begin

  wren_sig <= hp_dout_ram(2*ADDRESS_WIDTH);
  rdaddress_sig <= hp_dout_ram(2*ADDRESS_WIDTH - 1 downto ADDRESS_WIDTH);
  wraddress_sig <= hp_dout_ram(ADDRESS_WIDTH - 1 downto 0);
  
  hp_din_ram <= wren_reg & rdaddress_reg & wraddress_reg;

  process (clk1) begin
    if (clk1'event and clk1 = '1')then
      dataa_reg     <= dataa;
      datab_reg     <= datab;
      wren_reg      <= wren;
      rdaddress_reg <= rdaddress;
      wraddress_reg <= wraddress;
    end if;
  end process;

  hp_dataa_in : component hyperpipe
    generic map (
      CYCLES => INCYCLES,
      WIDTH  => IN_WIDTH)
    port map (
      clk  => clk1,
      din  => dataa_reg,
      dout => dataa_sig);

  hp_datab_in : component hyperpipe
    generic map (
      CYCLES => INCYCLES,
      WIDTH  => IN_WIDTH)
    port map (
      clk  => clk1,
      din  => datab_reg,
      dout => datab_sig);

  mult_inst : component mult
    port map (
      dataa  => dataa_sig,   --  dataa.dataa
      result => mult_to_ram, -- result.result
      datab  => datab_sig,   --  datab.datab
      clock  => clk1);       --  clock.clk

  hp_int : component hyperpipe
    generic map (
      CYCLES => INTCYCLES,
      WIDTH  => 2*IN_WIDTH)
    port map (
      clk  => clk1,
      din  => mult_to_ram,
      dout => mult_to_ram_sig);

  hp_ram_inputs : component hyperpipe
    generic map (
      CYCLES => 2+INCYCLES+INTCYCLES,
      WIDTH  => 1+(2*ADDRESS_WIDTH))
    port map (
      clk  => clk1,
      din  => hp_din_ram,
      dout => hp_dout_ram);

  ram_inst : component ram
    port map (
      data      => mult_to_ram_sig, --      data.datain
      q         => ram_out,         --         q.dataout
      wraddress => wraddress_sig,   -- wraddress.wraddress
      rdaddress => rdaddress_sig,   -- rdaddress.rdaddress
      wren      => wren_sig,        --      wren.wren
      clock     => clk1);           --     clock.clk

  hp_out : component hyperpipe
    generic map (
      CYCLES => OUTCYCLES,
      WIDTH  => 2*IN_WIDTH)
    port map (
      clk  => clk1,
      din  => ram_out,
      dout => ram_out_sig);

  lvds_inst : component lvds
    port map (
      inclock       => clk1,                --       inclock.export
      pll_areset    => pllreset,            --    pll_areset.export
      coreclock     => coreclock_out,       --     coreclock.export
      pll_locked    => plllocked,           --    pll_locked.export
      tx_in         => ram_out_sig,         --         tx_in.export
      tx_out_p      => pipemult_out_p,      --      tx_out_p.export
      tx_out_n      => pipemult_out_n,      --      tx_out_n.export
      tx_outclock_p => pipemult_out_clk_p,  -- tx_outclock_p.export
      tx_outclock_n => pipemult_out_clk_n); -- tx_outclock_n.export

end architecture;
