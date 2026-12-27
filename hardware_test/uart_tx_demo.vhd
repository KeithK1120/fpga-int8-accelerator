library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_tx_demo is
    port (
        clk     : in std_logic;
        uart_tx : out std_logic
    );
end uart_tx_demo;

architecture Behavioral of uart_tx_demo is

    constant CLK_FREQ : positive := 12000000;
    constant BAUD     : positive := 115200;

    type byte_array is array (natural range <>)
        of std_logic_vector(7 downto 0);

    -- ASCII: FPGA TX OK followed by CR and LF
    constant MESSAGE : byte_array := (
        x"46", x"50", x"47", x"41",
        x"20", x"54", x"58", x"20",
        x"4F", x"4B", x"0D", x"0A"
    );

    type state_type is (
        RESET_TX,
        WAIT_GAP,
        SEND_BYTE,
        WAIT_DONE
    );

    signal state : state_type := RESET_TX;

    signal char_idx : natural range 0 to MESSAGE'high
        := 0;

    signal gap_count : natural range 0 to CLK_FREQ-1
        := 0;

    signal rst      : std_logic;
    signal tx_start : std_logic;
    signal tx_done  : std_logic;

    signal tx_data : std_logic_vector(7 downto 0);

begin

    rst <= '1' when state = RESET_TX else '0';

    tx_start <= '1' when state = SEND_BYTE
                else '0';

    tx_data <= MESSAGE(char_idx);

    TRANSMITTER: entity work.uart_tx
        generic map (
            CLK_FREQ => CLK_FREQ,
            BAUD     => BAUD
        )
        port map (
            clk     => clk,
            rst     => rst,
            start   => tx_start,
            data_in => tx_data,
            tx      => uart_tx,
            busy    => open,
            done    => tx_done
        );

    process(clk)
    begin

        if rising_edge(clk) then

            case state is

                when RESET_TX =>

                    char_idx <= 0;
                    gap_count <= 0;

                    state <= WAIT_GAP;

                when WAIT_GAP =>

                    if gap_count = CLK_FREQ-1 then

                        gap_count <= 0;
                        char_idx <= 0;

                        state <= SEND_BYTE;

                    else

                        gap_count <= gap_count + 1;

                    end if;

                when SEND_BYTE =>

                    state <= WAIT_DONE;

                when WAIT_DONE =>

                    if tx_done = '1' then

                        if char_idx = MESSAGE'high then

                            state <= WAIT_GAP;

                        else

                            char_idx <= char_idx + 1;
                            state <= SEND_BYTE;

                        end if;

                    end if;

            end case;

        end if;

    end process;

end Behavioral;
