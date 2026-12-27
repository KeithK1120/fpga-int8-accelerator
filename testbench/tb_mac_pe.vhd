library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_mac_pe is
end tb_mac_pe;

architecture Behavioral of tb_mac_pe is

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en  : std_logic := '0';

    signal a_in : signed(7 downto 0) :=
                  (others => '0');

    signal b_in : signed(7 downto 0) :=
                  (others => '0');

    signal a_out : signed(7 downto 0);
    signal b_out : signed(7 downto 0);
    signal acc_out : signed(31 downto 0);

begin

    DUT: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_in,
            b_in    => b_in,
            a_out   => a_out,
            b_out   => b_out,
            acc_out => acc_out
        );

    clk <= not clk after 5 ns;

    process

        procedure test_cycle (
            r, e : std_logic;
            a, b : integer;
            expected_acc : integer;
            expected_a   : integer;
            expected_b   : integer
        ) is
        begin

            wait until falling_edge(clk);

            rst <= r;
            en <= e;
            a_in <= to_signed(a, 8);
            b_in <= to_signed(b, 8);

            wait until rising_edge(clk);
            wait for 1 ns;

            assert acc_out = to_signed(expected_acc, 32)
                report "Accumulator mismatch"
                severity failure;

            assert a_out = to_signed(expected_a, 8)
                report "A forwarding mismatch"
                severity failure;

            assert b_out = to_signed(expected_b, 8)
                report "B forwarding mismatch"
                severity failure;

        end procedure;

    begin

        -- Reset
        test_cycle('1', '0', 0, 0, 0, 0, 0);

        -- Positive and negative arithmetic
        test_cycle('0', '1', 3, 4, 12, 3, 4);
        test_cycle('0', '1', -5, 6, -18, -5, 6);
        test_cycle('0', '1', -7, -2, -4, -7, -2);

        -- Zero multiplication
        test_cycle('0', '1', 0, 127, -4, 0, 127);

        -- INT8 boundary values
        test_cycle('0', '1', -128, -128,
                   16380, -128, -128);

        test_cycle('0', '1', -128, 127,
                   124, -128, 127);

        -- Disabled
        test_cycle('0', '0', 99, 99,
                   124, -128, 127);

        -- Reset overrides enable
        test_cycle('1', '1', 99, 99, 0, 0, 0);

        -- Accumulation restarts correctly
        test_cycle('0', '1', 2, 3, 6, 2, 3);

        report "ALL MAC TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
