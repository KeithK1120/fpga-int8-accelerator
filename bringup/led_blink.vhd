library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity led_blink is
    generic (
        HALF_PERIOD : positive := 6000000
    );
    port (
        clk : in std_logic;
        led : out std_logic
    );
end led_blink;

architecture Behavioral of led_blink is

    signal counter : integer range 0 to HALF_PERIOD - 1 := 0;
    signal led_state : std_logic := '0';

begin

    process(clk)
    begin

        if rising_edge(clk) then

            if counter = HALF_PERIOD - 1 then
                counter <= 0;
                led_state <= not led_state;
            else
                counter <= counter + 1;
            end if;

        end if;

    end process;

    led <= led_state;

end Behavioral;
