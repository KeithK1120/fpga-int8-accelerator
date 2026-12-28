library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_matrix_packet_controller is
end tb_matrix_packet_controller;

architecture Behavioral of tb_matrix_packet_controller is

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';

    signal rx_data : std_logic_vector(7 downto 0)
        := (others => '0');

    signal rx_valid : std_logic := '0';
    signal rx_error : std_logic := '0';

    signal tx_data : std_logic_vector(7 downto 0);
    signal tx_start : std_logic;

    signal tx_busy : std_logic := '0';
    signal tx_done : std_logic := '0';

    signal error_led : std_logic;

    signal tx_count : natural := 0;

    signal mock_timer : natural range 0 to 2 := 0;

    type byte_array is array (natural range <>)
        of std_logic_vector(7 downto 0);

    type integer_array is array (natural range <>)
        of integer;

    constant A_BYTES : byte_array(0 to 15) := (
        x"01", x"02", x"03", x"04",
        x"05", x"06", x"07", x"08",
        x"FF", x"02", x"FD", x"04",
        x"00", x"01", x"00", x"FF"
    );

    constant B_BYTES : byte_array(0 to 15) := (
        x"01", x"00", x"02", x"FF",
        x"00", x"01", x"FE", x"03",
        x"02", x"FF", x"00", x"04",
        x"01", x"02", x"03", x"00"
    );

    constant EXPECTED_C : integer_array(0 to 15) := (
        11,  7, 10, 17,
        27, 15, 22, 41,
        -3, 13,  6, -5,
        -1, -1, -5,  3
    );

    function build_expected return byte_array is

        variable result : byte_array(0 to 66);

        variable word32 :
            std_logic_vector(31 downto 0);

        variable checksum :
            std_logic_vector(7 downto 0)
            := (others => '0');

    begin

        result(0) := x"5A";
        result(1) := x"A5";

        for i in 0 to 15 loop

            word32 := std_logic_vector(
                to_signed(EXPECTED_C(i), 32)
            );

            for j in 0 to 3 loop

                result(2+4*i+j) :=
                    word32(8*j+7 downto 8*j);

                checksum := checksum xor
                    result(2+4*i+j);

            end loop;

        end loop;

        result(66) := checksum;

        return result;

    end function;

    constant EXPECTED_RESPONSE :
        byte_array(0 to 66) := build_expected;

begin

    DUT: entity work.matrix_packet_controller
        generic map (
            RX_TIMEOUT_CYCLES => 32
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

    clk <= not clk after 5 ns;

    -- Simulate UART TX handshakes
    process(clk)
    begin

        if rising_edge(clk) then

            tx_done <= '0';

            if rst = '1' then

                tx_busy <= '0';
                tx_count <= 0;
                mock_timer <= 0;

            elsif tx_busy = '1' then

                if mock_timer = 0 then

                    tx_busy <= '0';
                    tx_done <= '1';

                else

                    mock_timer <= mock_timer - 1;

                end if;

            elsif tx_start = '1' then

                assert tx_count < 134
                    report "Unexpected response byte"
                    severity failure;

                assert tx_data =
                    EXPECTED_RESPONSE(tx_count mod 67)

                    report "Response mismatch at byte " &
                        integer'image(tx_count mod 67)

                    severity failure;

                tx_count <= tx_count + 1;

                tx_busy <= '1';
                mock_timer <= 2;

            end if;

        end if;

    end process;

    process

        procedure send_byte (
            value : std_logic_vector(7 downto 0)
        ) is
        begin

            wait until falling_edge(clk);

            rx_data <= value;
            rx_valid <= '1';

            wait until falling_edge(clk);

            rx_valid <= '0';

        end procedure;

        procedure send_packet (
            good_checksum : boolean
        ) is

            variable checksum :
                std_logic_vector(7 downto 0)
                := (others => '0');

        begin

            send_byte(x"A5");
            send_byte(x"5A");

            for i in 0 to 15 loop

                send_byte(A_BYTES(i));

                checksum := checksum xor A_BYTES(i);

            end loop;

            for i in 0 to 15 loop

                send_byte(B_BYTES(i));

                checksum := checksum xor B_BYTES(i);

            end loop;

            if good_checksum then

                send_byte(checksum);

            else

                send_byte(checksum xor x"01");

            end if;

        end procedure;

    begin

        wait for 20 ns;
        rst <= '0';

        -- Test invalid checksum
        send_packet(false);

        wait for 500 ns;

        assert tx_count = 0 and error_led = '1'
            report "Invalid checksum was accepted"
            severity failure;

        report "CHECKSUM ERROR TEST PASSED"
            severity note;

        -- Test incomplete packet
        send_byte(x"A5");
        send_byte(x"5A");
        send_byte(x"12");

        wait for 1000 ns;

        assert tx_count = 0
            report "Incomplete packet generated response"
            severity failure;

        -- Valid request following timeout
        send_packet(true);

        wait until tx_count = 67 for 20 us;

        assert tx_count = 67
            report "First response incomplete"
            severity failure;

        wait for 100 ns;

        report "FIRST VALID PACKET PASSED"
            severity note;

        -- Verify repeated transactions
        send_packet(true);

        wait until tx_count = 134 for 20 us;

        assert tx_count = 134
            report "Second response incomplete"
            severity failure;

        wait for 100 ns;

        report "SECOND VALID PACKET PASSED"
            severity note;

        report "ALL MATRIX PACKET TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
