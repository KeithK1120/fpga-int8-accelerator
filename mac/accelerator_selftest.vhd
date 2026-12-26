library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity accelerator_selftest is
    port (
        clk      : in std_logic;
        pass_led : out std_logic;
        fail_led : out std_logic
    );
end accelerator_selftest;

architecture Behavioral of accelerator_selftest is

    constant N : positive := 4;
    constant LATENCY : positive := 3*N;

    type matrix_t is array (
        0 to N-1,
        0 to N-1
    ) of integer;

    type state_type is (
        RESET_CORE,
        ISSUE,
        WAIT_RESULT,
        PASSED,
        FAILED
    );

    signal state : state_type := RESET_CORE;

    -- Test matrices
    constant A_TEST : matrix_t := (
        ( 1,  2,  3,  4),
        ( 5,  6,  7,  8),
        (-1,  2, -3,  4),
        ( 0,  1,  0, -1)
    );

    constant B_TEST : matrix_t := (
        (1,  0,  2, -1),
        (0,  1, -2,  3),
        (2, -1,  0,  4),
        (1,  2,  3,  0)
    );

    constant C_EXPECTED : matrix_t := (
        (11,  7, 10, 17),
        (27, 15, 22, 41),
        (-3, 13,  6, -5),
        (-1, -1, -5,  3)
    );

    constant IDENTITY : matrix_t := (
        (1, 0, 0, 0),
        (0, 1, 0, 0),
        (0, 0, 1, 0),
        (0, 0, 0, 1)
    );

    constant MAX_TEST : matrix_t :=
        (others => (others => -128));

    constant MAX_RESULT : matrix_t :=
        (others => (others => 65536));

    -- Pack matrices into INT8 or INT32 vectors
    function pack_matrix (
        M : matrix_t;
        W : positive
    ) return std_logic_vector is

        variable packed : std_logic_vector(
            N*N*W-1 downto 0
        );

        variable lo : integer;

    begin

        for i in 0 to N-1 loop

            for j in 0 to N-1 loop

                lo := W*(i*N+j);

                packed(lo+W-1 downto lo) :=
                    std_logic_vector(
                        to_signed(M(i,j), W)
                    );

            end loop;

        end loop;

        return packed;

    end function;

    -- Store all three test cases
    type input_array is array (0 to 2) of
        std_logic_vector(N*N*8-1 downto 0);

    type output_array is array (0 to 2) of
        std_logic_vector(N*N*32-1 downto 0);

    constant TEST_A : input_array := (
        pack_matrix(A_TEST, 8),
        pack_matrix(A_TEST, 8),
        pack_matrix(MAX_TEST, 8)
    );

    constant TEST_B : input_array := (
        pack_matrix(B_TEST, 8),
        pack_matrix(IDENTITY, 8),
        pack_matrix(MAX_TEST, 8)
    );

    constant EXPECTED_C : output_array := (
        pack_matrix(C_EXPECTED, 32),
        pack_matrix(A_TEST, 32),
        pack_matrix(MAX_RESULT, 32)
    );

    signal test_idx : natural range 0 to 2 := 0;

    signal elapsed : natural range 0 to LATENCY := 0;

    signal rst   : std_logic;
    signal start : std_logic;
    signal busy  : std_logic;
    signal done  : std_logic;

    signal matrix_a : std_logic_vector(N*N*8-1 downto 0);
    signal matrix_b : std_logic_vector(N*N*8-1 downto 0);
    signal matrix_c : std_logic_vector(N*N*32-1 downto 0);

begin

    DUT: entity work.matrix_controller
        generic map (
            N => N
        )
        port map (
            clk      => clk,
            rst      => rst,
            start    => start,
            matrix_a => matrix_a,
            matrix_b => matrix_b,
            busy     => busy,
            done     => done,
            matrix_c => matrix_c
        );

    matrix_a <= TEST_A(test_idx);
    matrix_b <= TEST_B(test_idx);

    rst <= '1' when state = RESET_CORE
           else '0';

    start <= '1' when state = ISSUE
             else '0';

    process(clk)
    begin

        if rising_edge(clk) then

            case state is

                when RESET_CORE =>

                    test_idx <= 0;
                    elapsed <= 0;

                    state <= ISSUE;

                when ISSUE =>

                    elapsed <= 0;
                    state <= WAIT_RESULT;

                when WAIT_RESULT =>

                    if done = '1' then

                        if matrix_c /= EXPECTED_C(test_idx)
                            or elapsed /= LATENCY
                            or busy /= '0' then

                            state <= FAILED;

                        elsif test_idx = TEST_A'high then

                            state <= PASSED;

                        else

                            test_idx <= test_idx + 1;
                            state <= ISSUE;

                        end if;

                    elsif elapsed = LATENCY
                        or busy /= '1' then

                        state <= FAILED;

                    else

                        elapsed <= elapsed + 1;

                    end if;

                when PASSED =>
                    null;

                when FAILED =>
                    null;

            end case;

        end if;

    end process;

    pass_led <= '1' when state = PASSED else '0';
    fail_led <= '1' when state = FAILED else '0';

end Behavioral;
