library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_systolic_array_2x2 is
end tb_systolic_array_2x2;

architecture Behavioral of tb_systolic_array_2x2 is

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en  : std_logic := '0';

    signal a_row0 : signed(7 downto 0) := (others => '0');
    signal a_row1 : signed(7 downto 0) := (others => '0');

    signal b_col0 : signed(7 downto 0) := (others => '0');
    signal b_col1 : signed(7 downto 0) := (others => '0');

    signal c00 : signed(31 downto 0);
    signal c01 : signed(31 downto 0);
    signal c10 : signed(31 downto 0);
    signal c11 : signed(31 downto 0);

begin

    DUT: entity work.systolic_array_2x2
        port map (
            clk    => clk,
            rst    => rst,
            en     => en,
            a_row0 => a_row0,
            a_row1 => a_row1,
            b_col0 => b_col0,
            b_col1 => b_col1,
            c00    => c00,
            c01    => c01,
            c10    => c10,
            c11    => c11
        );

    clk <= not clk after 5 ns;

    process

        procedure test_cycle (
            r, e : std_logic;
            a0, a1, b0, b1 : integer;
            exp00, exp01, exp10, exp11 : integer
        ) is

        begin

            wait until falling_edge(clk);

            rst <= r;
            en <= e;

            a_row0 <= to_signed(a0, 8);
            a_row1 <= to_signed(a1, 8);

            b_col0 <= to_signed(b0, 8);
            b_col1 <= to_signed(b1, 8);

            wait until rising_edge(clk);
            wait for 1 ns;

            assert c00 = to_signed(exp00, 32)
                report "C00 mismatch"
                severity failure;

            assert c01 = to_signed(exp01, 32)
                report "C01 mismatch"
                severity failure;

            assert c10 = to_signed(exp10, 32)
                report "C10 mismatch"
                severity failure;

            assert c11 = to_signed(exp11, 32)
                report "C11 mismatch"
                severity failure;

        end procedure;

    begin

        -- Initial reset
        test_cycle('1', '0', 0, 0, 0, 0,
                   0, 0, 0, 0);

        -- Test 1: Positive matrix multiplication
        test_cycle('0', '1', 1, 0, 5, 0,
                   5, 0, 0, 0);

        -- Pause the array with unrelated inputs
        test_cycle('0', '0', 99, 99, 99, 99,
                   5, 0, 0, 0);

        -- Resume calculation
        test_cycle('0', '1', 2, 3, 7, 6,
                   19, 6, 15, 0);

        test_cycle('0', '1', 0, 4, 0, 8,
                   19, 22, 43, 18);

        test_cycle('0', '1', 0, 0, 0, 0,
                   19, 22, 43, 50);

        report "POSITIVE MATRIX TEST PASSED"
            severity note;

        -- Reset between matrices
        test_cycle('1', '1', 0, 0, 0, 0,
                   0, 0, 0, 0);

        -- Test 2: Signed matrix multiplication
        test_cycle('0', '1', -2, 0, 6, 0,
                   -12, 0, 0, 0);

        test_cycle('0', '1', 3, 4, -8, -7,
                   -36, 14, 24, 0);

        test_cycle('0', '1', 0, -5, 0, 9,
                   -36, 41, 64, -28);

        test_cycle('0', '1', 0, 0, 0, 0,
                   -36, 41, 64, -73);

        report "SIGNED MATRIX TEST PASSED"
            severity note;

        -- Reset again
        test_cycle('1', '0', 0, 0, 0, 0,
                   0, 0, 0, 0);

        -- Test 3: INT8 boundary values
        test_cycle('0', '1', -128, 0, -128, 0,
                   16384, 0, 0, 0);

        test_cycle('0', '1', -128, -128,
                   -128, -128,
                   32768, 16384, 16384, 0);

        test_cycle('0', '1', 0, -128, 0, -128,
                   32768, 32768, 32768, 16384);

        test_cycle('0', '1', 0, 0, 0, 0,
                   32768, 32768, 32768, 32768);

        report "INT8 BOUNDARY TEST PASSED"
            severity note;

        report "ALL 2X2 SYSTOLIC ARRAY TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
