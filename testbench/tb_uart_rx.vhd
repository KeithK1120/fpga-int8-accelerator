library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_uart_rx is
end tb_uart_rx;

architecture Behavioral of tb_uart_rx is

    constant BIT_PERIOD : time := 8681 ns;

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';

    signal rx : std_logic := '1';

    signal data_out : std_logic_vector(7 downto 0);

    signal valid       : std_logic;
    signal frame_error : std_logic;

    signal rx_count    : natural := 0;
    signal error_count : natural := 0;

    type byte_array is array (natural range <>)
        of std_logic_vector(7 downto 0);

    constant EXPECTED : byte_array := (
        x"53", x"00", x"FF", x"A6", x"3C"
    );

begin

    DUT: entity work.uart_rx
        generic map (
            CLK_FREQ => 12000000,
            BAUD     => 115200
        )
        port map (
            clk         => clk,
            rst         => rst,
            rx          => rx,
            data_out    => data_out,
            valid       => valid,
            frame_error => frame_error
        );

    clk <= not clk after 41.667 ns;

    -- Monitor received data
    process(clk)
    begin

        if rising_edge(clk) then

            if valid = '1' then

                assert rx_count < EXPECTED'length
                    report "Unexpected extra byte"
                    severity failure;

                if rx_count < EXPECTED'length then

                    assert data_out = EXPECTED(rx_count)
                        report "Received byte mismatch"
                        severity failure;

                    rx_count <= rx_count + 1;

                end if;

            end if;

            if frame_error = '1' then

                error_count <= error_count + 1;

            end if;

            assert not (
                valid = '1' and frame_error = '1'
            )
                report "Invalid byte marked as valid"
                severity failure;

        end if;

    end process;

    -- Generate UART input stimulus
    process

        procedure send_byte (
            value      : std_logic_vector(7 downto 0);
            stop_level : std_logic := '1'
        ) is
        begin

            -- Start bit
            rx <= '0';
            wait for BIT_PERIOD;

            -- Eight data bits, LSB first
            for i in 0 to 7 loop

                rx <= value(i);
                wait for BIT_PERIOD;

            end loop;

            -- Stop bit
            rx <= stop_level;
            wait for BIT_PERIOD;

        end procedure;

    begin

        wait for 500 ns;
        rst <= '0';

        wait for 1234 ns;

        -- False start: short low pulse
        rx <= '0';
        wait for 1 us;

        rx <= '1';
        wait for 2*BIT_PERIOD;

        assert rx_count = 0 and error_count = 0
            report "False start was not rejected"
            severity failure;

        report "FALSE START TEST PASSED"
            severity note;

        -- Four valid back-to-back UART frames
        send_byte(x"53");
        send_byte(x"00");
        send_byte(x"FF");
        send_byte(x"A6");

        wait for BIT_PERIOD;

        assert rx_count = 4 and error_count = 0
            report "Valid reception test failed"
            severity failure;

        report "VALID BYTE TESTS PASSED"
            severity note;

        -- Invalid stop bit
        send_byte(x"99", '0');

        rx <= '1';
        wait for 2*BIT_PERIOD;

        assert error_count = 1
            report "Framing error not detected"
            severity failure;

        assert rx_count = 4
            report "Invalid frame accepted"
            severity failure;

        report "FRAMING ERROR TEST PASSED"
            severity note;

        -- Verify recovery
        send_byte(x"3C");

        wait for BIT_PERIOD;

        assert rx_count = 5 and error_count = 1
            report "Receiver recovery failed"
            severity failure;

        report "RECEIVER RECOVERY TEST PASSED"
            severity note;

        report "ALL UART RX TESTS PASSED"
            severity note;

        wait;

    end process;

end Behavioral;
