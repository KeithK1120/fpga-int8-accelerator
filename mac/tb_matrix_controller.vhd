library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_matrix_controller is
end tb_matrix_controller;

architecture Behavioral of tb_matrix_controller is

    constant N : positive := 4;
    constant LATENCY : positive := 3*N;

    type matrix_t is array (
        0 to N-1,
        0 to N-1
    ) of integer;

    signal clk   : std_logic := '0';
    signal rst   : std_logic := '1';
    signal start : std_logic := '0';

    signal busy : std_logic;
    signal done : std_logic;

    signal matrix_a : std_logic_vector(N*N*8-1 downto 0)
        := (others => '0');

    signal matrix_b : std_logic_vector(N*N*8-1 downto 0)
        := (others => '0');

    signal matrix_c : std_logic_vector(N*N*32-1 downto 0);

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

    -- Convert a matrix to a packed INT8 vector
    function pack_matrix(M : matrix_t)
        return std_logic_vector is

        variable packed : std_logic_vector(
            N*N*8-1 downto 0
        );

        variable lo : integer;

    begin

        for i in 0 to N-1 loop

            for j in 0 to N-1 loop

                lo := 8*(i*N+j);

                packed(lo+7 downto lo) :=
                    std_logic_vector(
                        to_signed(M(i,j), 8)
                    );

            end loop;

        end loop;

        return packed;

    end function;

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

    clk <= not clk after 5 ns;

    process

        procedure run_test (
            test_name : string;
            A, B      : matrix_t
        ) is

            variable ref_sum : integer;
            variable lo      : integer;

            variable old_result : std_logic_vector(
                N*N*32-1 downto 0
            );

        begin

            wait until falling_edge(clk);

            old_result := matrix_c;

            matrix_a <= pack_matrix(A);
            matrix_b <= pack_matrix(B);

            start <= '1';

            -- Accept start
            wait until rising_edge(clk);
            wait for 1 ns;

            assert busy = '1' and done = '0'
                report "Failed to accept start"
                severity failure;

            -- Wait for expected transaction latency
            for elapsed in 1 to LATENCY loop

                wait until falling_edge(clk);

                start <= '0';

                -- Change inputs after they are captured
                matrix_a <= (others => '1');
                matrix_b <= (others => '1');

                -- Attempt another start while busy
                if elapsed = 3 then
                    start <= '1';
                end if;

                wait until rising_edge(clk);
                wait for 1 ns;

                if elapsed < LATENCY then

                    assert busy = '1' and done = '0'
                        report "Incorrect busy/done timing"
                        severity failure;

                    assert matrix_c = old_result
                        report "Output buffer changed early"
                        severity failure;

                else

                    assert busy = '0' and done = '1'
                        report "Incorrect completion latency"
                        severity failure;

                end if;

            end loop;

            -- Compare the result with a reference model
            for i in 0 to N-1 loop

                for j in 0 to N-1 loop

                    ref_sum := 0;

                    for k in 0 to N-1 loop

                        ref_sum := ref_sum +
                            A(i,k)*B(k,j);

                    end loop;

                    lo := 32*(i*N+j);

                    assert signed(
                        matrix_c(lo+31 downto lo)
                    ) = to_signed(ref_sum, 32)

                        report test_name &
                            ": mismatch at row " &
                            integer'image(i) &
                            ", column " &
                            integer'image(j)

                        severity failure;

                end loop;

            end loop;

            -- Done must be a one-cycle pulse
            wait until falling_edge(clk);
            start <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert done = '0' and busy = '0'
                report "Done pulse did not clear"
                severity failure;

            report test_name & " PASSED"
                severity note;

        end procedure;

    begin

        -- Initial reset
        wait until rising_edge(clk);
        wait for 1 ns;

        assert matrix_c = (matrix_c'range => '0')
            report "Reset failed"
            severity failure;

        wait until falling_edge(clk);
        rst <= '0';

        -- Matrix multiplication tests
        run_test("MIXED SIGN MATRIX", A_TEST, B_TEST);

        run_test("IDENTITY MATRIX", A_TEST, IDENTITY);

        run_test("INT8 BOUNDARY", MAX_TEST, MAX_TEST);

        report "ALL MATRIX CONTROLLER TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
