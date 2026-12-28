library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fpga_matrix_accelerator is

    port (
        clk       : in std_logic;
        uart_rx   : in std_logic;
        uart_tx   : out std_logic;
        error_led : out std_logic
    );

end fpga_matrix_accelerator;

architecture Structural of fpga_matrix_accelerator is

    signal rst : std_logic := '1';

    signal rx_data : std_logic_vector(7 downto 0);
    signal rx_valid : std_logic;
    signal rx_error : std_logic;

    signal tx_data : std_logic_vector(7 downto 0);
    signal tx_start : std_logic;
    signal tx_busy  : std_logic;
    signal tx_done  : std_logic;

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
            data_in => tx_data,
            tx      => uart_tx,
            busy    => tx_busy,
            done    => tx_done
        );

    PACKET_CONTROLLER:
        entity work.matrix_packet_controller

        generic map (
            RX_TIMEOUT_CYCLES => 1200000
        )

        port map (
            clk       => clk,
            rst       => rst,
            rx_data   => rx_data,
            rx_valid  => rx_valid,
            rx_error  => rx_error,
            tx_data   => tx_data,
            tx_start  => tx_start,
            tx_busy   => tx_busy,
            tx_done   => tx_done,
            error_led => error_led
        );

end Structural;
