library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_mac_selftest is
end tb_mac_selftest;

architecture Behavioral of tb_mac_selftest is

    signal clk      : std_logic := '0';
    signal pass_led : std_logic;
    signal fail_led : std_logic;

begin

    DUT: entity work.mac_selftest
        port map (
            clk      => clk,
            pass_led => pass_led,
            fail_led => fail_led
        );

    clk <= not clk after 5 ns;

    process
    begin

        wait for 500 ns;

        assert pass_led = '1'
            report "Hardware self-test did not pass"
            severity failure;

        assert fail_led = '0'
            report "Hardware self-test reported failure"
            severity failure;

        report "MAC HARDWARE SELF-TEST PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
