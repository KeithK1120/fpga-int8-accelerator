library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity systolic_array_2x2 is
    port (
        clk : in std_logic;
        rst : in std_logic;
        en  : in std_logic;

        a_row0 : in signed(7 downto 0);
        a_row1 : in signed(7 downto 0);

        b_col0 : in signed(7 downto 0);
        b_col1 : in signed(7 downto 0);

        c00 : out signed(31 downto 0);
        c01 : out signed(31 downto 0);
        c10 : out signed(31 downto 0);
        c11 : out signed(31 downto 0)
    );
end systolic_array_2x2;

architecture Structural of systolic_array_2x2 is

    -- Horizontal connections
    signal a_top    : signed(7 downto 0);
    signal a_bottom : signed(7 downto 0);

    -- Vertical connections
    signal b_left   : signed(7 downto 0);
    signal b_right  : signed(7 downto 0);

begin

    PE00: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_row0,
            b_in    => b_col0,
            a_out   => a_top,
            b_out   => b_left,
            acc_out => c00
        );

    PE01: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_top,
            b_in    => b_col1,
            a_out   => open,
            b_out   => b_right,
            acc_out => c01
        );

    PE10: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_row1,
            b_in    => b_left,
            a_out   => a_bottom,
            b_out   => open,
            acc_out => c10
        );

    PE11: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_bottom,
            b_in    => b_right,
            a_out   => open,
            b_out   => open,
            acc_out => c11
        );

end Structural;
