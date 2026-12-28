library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_rx is

    generic (
        CLK_FREQ : positive := 12000000;
        BAUD     : positive := 115200
    );

    port (
        clk : in std_logic;
        rst : in std_logic;

        rx : in std_logic;

        data_out    : out std_logic_vector(7 downto 0);
        valid       : out std_logic;
        frame_error : out std_logic
    );

end uart_rx;

architecture Behavioral of uart_rx is

    constant CLKS_PER_BIT : positive :=
        (CLK_FREQ + BAUD/2)/BAUD;

    constant HALF_BIT : positive :=
        CLKS_PER_BIT/2;

    type state_type is (
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT,
        WAIT_IDLE
    );

    signal state : state_type := IDLE;

    -- Two-flip-flop input synchronizer
    signal rx_meta : std_logic := '1';
    signal rx_sync : std_logic := '1';

    attribute ASYNC_REG : string;

    attribute ASYNC_REG of rx_meta : signal is "TRUE";
    attribute ASYNC_REG of rx_sync : signal is "TRUE";

    signal clk_count : natural range 0 to CLKS_PER_BIT-1
        := 0;

    signal bit_idx : natural range 0 to 7 := 0;

    signal data_reg : std_logic_vector(7 downto 0);

    signal output_reg : std_logic_vector(7 downto 0);

    signal valid_reg : std_logic := '0';
    signal error_reg : std_logic := '0';

begin

    data_out <= output_reg;

    valid <= valid_reg;
    frame_error <= error_reg;

    -- Synchronize the asynchronous input
    process(clk)
    begin

        if rising_edge(clk) then

            rx_meta <= rx;
            rx_sync <= rx_meta;

        end if;

    end process;

    -- UART receiver state machine
    process(clk)
    begin

        if rising_edge(clk) then

            if rst = '1' then

                state <= IDLE;

                clk_count <= 0;
                bit_idx <= 0;

                data_reg <= (others => '0');
                output_reg <= (others => '0');

                valid_reg <= '0';
                error_reg <= '0';

            else

                valid_reg <= '0';
                error_reg <= '0';

                case state is

                    when IDLE =>

                        clk_count <= 0;
                        bit_idx <= 0;

                        if rx_sync = '0' then

                            state <= START_BIT;

                        end if;

                    when START_BIT =>

                        if clk_count = HALF_BIT-1 then

                            clk_count <= 0;

                            if rx_sync = '0' then

                                state <= DATA_BITS;

                            else

                                -- False start
                                state <= IDLE;

                            end if;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                    when DATA_BITS =>

                        if clk_count = CLKS_PER_BIT-1 then

                            clk_count <= 0;

                            data_reg(bit_idx) <= rx_sync;

                            if bit_idx = 7 then

                                state <= STOP_BIT;

                            else

                                bit_idx <= bit_idx + 1;

                            end if;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                    when STOP_BIT =>

                        if clk_count = CLKS_PER_BIT-1 then

                            clk_count <= 0;

                            if rx_sync = '1' then

                                output_reg <= data_reg;
                                valid_reg <= '1';

                                state <= IDLE;

                            else

                                error_reg <= '1';

                                state <= WAIT_IDLE;

                            end if;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                    when WAIT_IDLE =>

                        if rx_sync = '1' then

                            state <= IDLE;

                        end if;

                end case;

            end if;

        end if;

    end process;

end Behavioral;
