library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_led_blink is
end tb_led_blink;

architecture Behavioral of tb_led_blink is

    signal clk : std_logic := '0';
    signal led : std_logic;

begin

    DUT: entity work.led_blink
        generic map (
            HALF_PERIOD => 4
        )
        port map (
            clk => clk,
            led => led
        );

    clk <= not clk after 5 ns;

    process
    begin

        for i in 1 to 8 loop

            wait until rising_edge(clk);
            wait for 1 ns;

            if i < 4 or i = 8 then
                assert led = '0'
                    report "Expected LED OFF"
                    severity failure;
            else
                assert led = '1'
                    report "Expected LED ON"
                    severity failure;
            end if;

        end loop;

        report "TEST PASSED" severity note;
        wait;

    end process;

end Behavioral;
