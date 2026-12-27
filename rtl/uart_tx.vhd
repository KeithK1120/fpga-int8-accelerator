library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_tx is

    generic (
        CLK_FREQ : positive := 12000000;
        BAUD     : positive := 115200
    );

    port (
        clk     : in std_logic;
        rst     : in std_logic;
        start   : in std_logic;
        data_in : in std_logic_vector(7 downto 0);

        tx      : out std_logic;
        busy    : out std_logic;
        done    : out std_logic
    );

end uart_tx;

architecture Behavioral of uart_tx is

    constant CLKS_PER_BIT : positive :=
        (CLK_FREQ + BAUD/2)/BAUD;

    type state_type is (
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT
    );

    signal state : state_type := IDLE;

    signal clk_count : natural range 0 to CLKS_PER_BIT-1
        := 0;

    signal bit_idx : natural range 0 to 7 := 0;

    signal data_reg : std_logic_vector(7 downto 0);

    signal tx_reg   : std_logic := '1';
    signal done_reg : std_logic := '0';

begin

    tx <= tx_reg;
    done <= done_reg;

    busy <= '0' when state = IDLE else '1';

    process(clk)
    begin

        if rising_edge(clk) then

            if rst = '1' then

                state <= IDLE;

                clk_count <= 0;
                bit_idx <= 0;

                data_reg <= (others => '0');

                tx_reg <= '1';
                done_reg <= '0';

            else

                done_reg <= '0';

                case state is

                    when IDLE =>

                        tx_reg <= '1';
                        clk_count <= 0;
                        bit_idx <= 0;

                        if start = '1' then

                            data_reg <= data_in;
                            tx_reg <= '0';

                            state <= START_BIT;

                        end if;

                    when START_BIT =>

                        if clk_count = CLKS_PER_BIT-1 then

                            clk_count <= 0;
                            bit_idx <= 0;

                            tx_reg <= data_reg(0);
                            state <= DATA_BITS;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                    when DATA_BITS =>

                        if clk_count = CLKS_PER_BIT-1 then

                            clk_count <= 0;

                            if bit_idx = 7 then

                                tx_reg <= '1';
                                state <= STOP_BIT;

                            else

                                bit_idx <= bit_idx + 1;

                                tx_reg <= data_reg(
                                    bit_idx+1
                                );

                            end if;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                    when STOP_BIT =>

                        if clk_count = CLKS_PER_BIT-1 then

                            clk_count <= 0;

                            done_reg <= '1';
                            state <= IDLE;

                        else

                            clk_count <= clk_count + 1;

                        end if;

                end case;

            end if;

        end if;

    end process;

end Behavioral;
