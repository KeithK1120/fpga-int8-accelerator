library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_echo_demo is

    port (
        clk       : in std_logic;
        uart_rx   : in std_logic;
        uart_tx   : out std_logic;
        error_led : out std_logic
    );

end uart_echo_demo;

architecture Behavioral of uart_echo_demo is

    signal rst : std_logic := '1';

    signal rx_data : std_logic_vector(7 downto 0);

    signal rx_valid : std_logic;
    signal rx_error : std_logic;

    signal tx_start : std_logic;
    signal tx_busy  : std_logic;

    signal pending : std_logic := '0';

    signal pending_data : std_logic_vector(7 downto 0);

    signal error_reg : std_logic := '0';

begin

    -- Startup reset
    process(clk)
    begin

        if rising_edge(clk) then

            rst <= '0';

        end if;

    end process;

    RECEIVER: entity work.uart_rx
        generic map (
            CLK_FREQ => 12000000,
            BAUD     => 115200
        )
        port map (
            clk         => clk,
            rst         => rst,
            rx          => uart_rx,
            data_out    => rx_data,
            valid       => rx_valid,
            frame_error => rx_error
        );

    TRANSMITTER: entity work.uart_tx
        generic map (
            CLK_FREQ => 12000000,
            BAUD     => 115200
        )
        port map (
            clk     => clk,
            rst     => rst,
            start   => tx_start,
            data_in => pending_data,
            tx      => uart_tx,
            busy    => tx_busy,
            done    => open
        );

    -- Start transmitting when a byte is pending
    -- and the transmitter is available
    tx_start <= '1' when pending = '1'
                and tx_busy = '0'
                else '0';

    error_led <= error_reg;

    -- Pending-byte buffer
    process(clk)
    begin

        if rising_edge(clk) then

            if rst = '1' then

                pending <= '0';

                pending_data <= (others => '0');

                error_reg <= '0';

            else

                -- Transmitter accepts the pending byte
                if tx_start = '1' then

                    pending <= '0';

                end if;

                -- Store newly received data
                if rx_valid = '1' then

                    if pending = '0'
                        or tx_start = '1' then

                        pending_data <= rx_data;

                        pending <= '1';

                    else

                        -- Buffer overflow
                        error_reg <= '1';

                    end if;

                end if;

                if rx_error = '1' then

                    error_reg <= '1';

                end if;

            end if;

        end if;

    end process;

end Behavioral;
