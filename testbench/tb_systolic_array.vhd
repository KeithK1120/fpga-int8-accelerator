library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_systolic_array is
end tb_systolic_array;

architecture Behavioral of tb_systolic_array is

    constant N : positive := 4;

    type matrix_t is array (
        0 to N-1,
        0 to N-1
    ) of integer;

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en  : std_logic := '0';

    signal a_bus : std_logic_vector(N*8-1 downto 0)
                   := (others => '0');

    signal b_bus : std_logic_vector(N*8-1 downto 0)
                   := (others => '0');

    signal c_bus : std_logic_vector(N*N*32-1 downto 0);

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

    constant IDENTITY : matrix_t := (
        (1, 0, 0, 0),
        (0, 1, 0, 0),
        (0, 0, 1, 0),
        (0, 0, 0, 1)
    );

    constant MAX_TEST : matrix_t :=
        (others => (others => -128));

begin

    DUT: entity work.systolic_array
        generic map (
            N => N
        )
        port map (
            clk   => clk,
            rst   => rst,
            en    => en,
            a_bus => a_bus,
            b_bus => b_bus,
            c_bus => c_bus
        );

    clk <= not clk after 5 ns;

    process

        procedure run_test (
            test_name : string;
            A, B      : matrix_t
        ) is

            variable expected : matrix_t :=
                (others => (others => 0));

            variable a_vec : std_logic_vector(
                N*8-1 downto 0
            );

            variable b_vec : std_logic_vector(
                N*8-1 downto 0
            );

            variable previous_c : std_logic_vector(
                N*N*32-1 downto 0
            );

            variable k       : integer;
            variable ref_sum : integer;
            variable lo      : integer;

        begin

            -- Reset the complete array
            wait until falling_edge(clk);

            rst <= '1';
            en  <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert c_bus = (c_bus'range => '0')
                report "Array reset failed"
                severity failure;

            -- Supply the skewed operands
            for t in 0 to 3*N-3 loop

                -- Insert a stall during computation
                if t = 2 then

                    wait until falling_edge(clk);

                    previous_c := c_bus;

                    rst <= '0';
                    en  <= '0';

                    a_bus <= (others => '1');
                    b_bus <= (others => '1');

                    wait until rising_edge(clk);
                    wait for 1 ns;

                    assert c_bus = previous_c
                        report "Stall test failed"
                        severity failure;

                end if;

                wait until falling_edge(clk);

                rst <= '0';
                en  <= '1';

                a_vec := (others => '0');
                b_vec := (others => '0');

                -- Input skewing
                for i in 0 to N-1 loop

                    k := t-i;

                    if k >= 0 and k < N then

                        a_vec(8*i+7 downto 8*i) :=
                            std_logic_vector(
                                to_signed(A(i, k), 8)
                            );

                        b_vec(8*i+7 downto 8*i) :=
                            std_logic_vector(
                                to_signed(B(k, i), 8)
                            );

                    end if;

                end loop;

                a_bus <= a_vec;
                b_bus <= b_vec;

                wait until rising_edge(clk);
                wait for 1 ns;

                -- Check every intermediate accumulator
                for i in 0 to N-1 loop

                    for j in 0 to N-1 loop

                        k := t-i-j;

                        if k >= 0 and k < N then

                            expected(i, j) :=
                                expected(i, j) +
                                A(i, k)*B(k, j);

                        end if;

                        lo := 32*(i*N+j);

                        assert signed(
                            c_bus(lo+31 downto lo)
                        ) = to_signed(expected(i, j), 32)

                            report test_name &
                                ": mismatch at row " &
                                integer'image(i) &
                                ", column " &
                                integer'image(j) &
                                ", cycle " &
                                integer'image(t)

                            severity failure;

                    end loop;

                end loop;

            end loop;

            -- Independently check final matrix product
            for i in 0 to N-1 loop

                for j in 0 to N-1 loop

                    ref_sum := 0;

                    for k in 0 to N-1 loop

                        ref_sum := ref_sum +
                            A(i, k)*B(k, j);

                    end loop;

                    lo := 32*(i*N+j);

                    assert signed(
                        c_bus(lo+31 downto lo)
                    ) = to_signed(ref_sum, 32)

                        report "Final matrix mismatch"
                        severity failure;

                end loop;

            end loop;

            wait until falling_edge(clk);
            en <= '0';

            report test_name & " PASSED"
                severity note;

        end procedure;

    begin

        run_test("MIXED SIGN MATRIX", A_TEST, B_TEST);

        run_test("IDENTITY MATRIX", A_TEST, IDENTITY);

        run_test("INT8 BOUNDARY", MAX_TEST, MAX_TEST);

        report "ALL 4X4 SYSTOLIC ARRAY TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
