library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity systolic_array is
    generic (
        N : positive := 4
    );

    port (
        clk : in std_logic;
        rst : in std_logic;
        en  : in std_logic;

        a_bus : in std_logic_vector(N*8-1 downto 0);
        b_bus : in std_logic_vector(N*8-1 downto 0);

        c_bus : out std_logic_vector(N*N*32-1 downto 0)
    );

end systolic_array;

architecture Structural of systolic_array is

    subtype int8_t  is signed(7 downto 0);
    subtype int32_t is signed(31 downto 0);

    type int8_grid is array (
        natural range <>,
        natural range <>
    ) of int8_t;

    type int32_grid is array (
        natural range <>,
        natural range <>
    ) of int32_t;

    -- Horizontal operand connections
    signal a_link : int8_grid(0 to N-1, 0 to N);

    -- Vertical operand connections
    signal b_link : int8_grid(0 to N, 0 to N-1);

    -- Accumulator outputs
    signal c_grid : int32_grid(0 to N-1, 0 to N-1);

begin

    -- Connect external input buses to the array edges
    INPUTS: for i in 0 to N-1 generate

        a_link(i, 0) <= signed(
            a_bus(8*i+7 downto 8*i)
        );

        b_link(0, i) <= signed(
            b_bus(8*i+7 downto 8*i)
        );

    end generate INPUTS;

    -- Generate N rows of N processing elements
    ROWS: for i in 0 to N-1 generate

        COLS: for j in 0 to N-1 generate

            PE: entity work.mac_pe
                port map (
                    clk     => clk,
                    rst     => rst,
                    en      => en,

                    a_in    => a_link(i, j),
                    b_in    => b_link(i, j),

                    a_out   => a_link(i, j+1),
                    b_out   => b_link(i+1, j),

                    acc_out => c_grid(i, j)
                );

            -- Pack every accumulator into the output bus
            c_bus(32*(i*N+j)+31 downto 32*(i*N+j))
                <= std_logic_vector(c_grid(i, j));

        end generate COLS;

    end generate ROWS;

end Structural;
