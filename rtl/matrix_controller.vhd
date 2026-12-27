library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity matrix_controller is

    generic (
        N : positive := 4
    );

    port (
        clk   : in std_logic;
        rst   : in std_logic;
        start : in std_logic;

        matrix_a : in std_logic_vector(N*N*8-1 downto 0);
        matrix_b : in std_logic_vector(N*N*8-1 downto 0);

        busy : out std_logic;
        done : out std_logic;

        matrix_c : out std_logic_vector(N*N*32-1 downto 0)
    );

end matrix_controller;

architecture Behavioral of matrix_controller is

    type state_type is (
        IDLE,
        CLEAR,
        COMPUTE,
        CAPTURE
    );

    signal state : state_type := IDLE;

    constant COMPUTE_CYCLES : positive := 3*N-2;

    signal cycle_idx : natural range 0 to COMPUTE_CYCLES-1
        := 0;

    -- Input matrix buffers
    signal a_buf : std_logic_vector(N*N*8-1 downto 0);
    signal b_buf : std_logic_vector(N*N*8-1 downto 0);

    -- Connections to the systolic array
    signal a_bus : std_logic_vector(N*8-1 downto 0);
    signal b_bus : std_logic_vector(N*8-1 downto 0);
    signal c_bus : std_logic_vector(N*N*32-1 downto 0);

    signal array_rst : std_logic;
    signal array_en  : std_logic;

    -- Output buffer
    signal c_reg : std_logic_vector(N*N*32-1 downto 0);

    signal done_reg : std_logic := '0';

begin

    -- Instantiate the parameterizable systolic array
    ARRAY_CORE: entity work.systolic_array
        generic map (
            N => N
        )
        port map (
            clk   => clk,
            rst   => array_rst,
            en    => array_en,
            a_bus => a_bus,
            b_bus => b_bus,
            c_bus => c_bus
        );

    -- Array control signals
    array_rst <= '1' when rst = '1' or state = CLEAR
                 else '0';

    array_en <= '1' when state = COMPUTE and rst = '0'
                else '0';

    busy <= '1' when state /= IDLE else '0';

    done <= done_reg;

    matrix_c <= c_reg;

    -- Automatic operand scheduling
    process(state, cycle_idx, a_buf, b_buf)

        variable a_vec : std_logic_vector(N*8-1 downto 0);
        variable b_vec : std_logic_vector(N*8-1 downto 0);

    begin

        a_vec := (others => '0');
        b_vec := (others => '0');

        if state = COMPUTE then

            for i in 0 to N-1 loop

                for k in 0 to N-1 loop

                    if cycle_idx = i+k then

                        a_vec(8*i+7 downto 8*i) :=
                            a_buf(
                                8*(i*N+k)+7 downto
                                8*(i*N+k)
                            );

                        b_vec(8*i+7 downto 8*i) :=
                            b_buf(
                                8*(k*N+i)+7 downto
                                8*(k*N+i)
                            );

                    end if;

                end loop;

            end loop;

        end if;

        a_bus <= a_vec;
        b_bus <= b_vec;

    end process;

    -- Main controller FSM
    process(clk)
    begin

        if rising_edge(clk) then

            if rst = '1' then

                state <= IDLE;
                cycle_idx <= 0;

                a_buf <= (others => '0');
                b_buf <= (others => '0');
                c_reg <= (others => '0');

                done_reg <= '0';

            else

                -- Done is normally low
                done_reg <= '0';

                case state is

                    when IDLE =>

                        if start = '1' then

                            a_buf <= matrix_a;
                            b_buf <= matrix_b;

                            cycle_idx <= 0;
                            state <= CLEAR;

                        end if;

                    when CLEAR =>

                        cycle_idx <= 0;
                        state <= COMPUTE;

                    when COMPUTE =>

                        if cycle_idx = COMPUTE_CYCLES-1 then

                            state <= CAPTURE;

                        else

                            cycle_idx <= cycle_idx + 1;

                        end if;

                    when CAPTURE =>

                        c_reg <= c_bus;
                        done_reg <= '1';

                        state <= IDLE;

                end case;

            end if;

        end if;

    end process;

end Behavioral;
