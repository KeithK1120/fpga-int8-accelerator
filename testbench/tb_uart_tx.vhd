library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_uart_tx is
end tb_uart_tx;

architecture Behavioral of tb_uart_tx is

    constant CLK_FREQ : positive := 12000000;
    constant BAUD     : positive := 115200;

    constant CLKS_PER_BIT : positive :=
        (CLK_FREQ + BAUD/2)/BAUD;

    signal clk   : std_logic := '0';
    signal rst   : std_logic := '1';
    signal start : std_logic := '0';

    signal data_in : std_logic_vector(7 downto 0)
        := (others => '0');

    signal tx   : std_logic;
    signal busy : std_logic;
    signal done : std_logic;

begin

    DUT: entity work.uart_tx
        generic map (
            CLK_FREQ => CLK_FREQ,
            BAUD     => BAUD
        )
        port map (
            clk     => clk,
            rst     => rst,
            start   => start,
            data_in => data_in,
            tx      => tx,
            busy    => busy,
            done    => done
        );

    clk <= not clk after 41.667 ns;

    process

        procedure test_byte (
            value : std_logic_vector(7 downto 0)
        ) is

            variable expected_bit : std_logic;

        begin

            wait until falling_edge(clk);

            data_in <= value;
            start <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            -- Change inputs after byte is captured
            start <= '0';
            data_in <= not value;

            -- Check start, 8 data bits, and stop
            for position in 0 to 9 loop

                if position = 0 then

                    expected_bit := '0';

                elsif position = 9 then

                    expected_bit := '1';

                else

                    expected_bit := value(position-1);

                end if;

                -- Check every clock cycle of this bit
                for tick in 0 to CLKS_PER_BIT-1 loop

                    assert tx = expected_bit
                        report "UART bit mismatch"
                        severity failure;

                    assert busy = '1'
                        report "Busy deasserted early"
                        severity failure;

                    assert done = '0'
                        report "Done asserted early"
                        severity failure;

                    -- Try starting another transmission
                    -- while already busy
                    if position = 3 and tick = 10 then
                        start <= '1';

                    elsif position = 3 and tick = 11 then
                        start <= '0';

                    end if;

                    wait until rising_edge(clk);
                    wait for 1 ns;

                end loop;

            end loop;

            assert tx = '1'
                report "TX did not return to idle"
                severity failure;

            assert busy = '0' and done = '1'
                report "Incorrect completion signals"
                severity failure;

            wait until rising_edge(clk);
            wait for 1 ns;

            assert done = '0'
                report "Done pulse did not clear"
                severity failure;

            report "UART BYTE TEST PASSED"
                severity note;

        end procedure;

    begin

        wait until rising_edge(clk);
        wait for 1 ns;

        assert tx = '1' and busy = '0'
            report "Reset failed"
            severity failure;

        wait until falling_edge(clk);
        rst <= '0';

        test_byte(x"53");
        test_byte(x"00");
        test_byte(x"FF");
        test_byte(x"A6");

        report "ALL UART TX TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
