library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_accelerator_selftest is
end tb_accelerator_selftest;

architecture Behavioral of tb_accelerator_selftest is

    signal clk      : std_logic := '0';
    signal pass_led : std_logic;
    signal fail_led : std_logic;

begin

    DUT: entity work.accelerator_selftest
        port map (
            clk      => clk,
            pass_led => pass_led,
            fail_led => fail_led
        );

    clk <= not clk after 5 ns;

    process
    begin

        wait for 1000 ns;

        assert pass_led = '1'
            report "Accelerator self-test did not pass"
            severity failure;

        assert fail_led = '0'
            report "Accelerator self-test reported failure"
            severity failure;

        report "FULL ACCELERATOR SELF-TEST PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
