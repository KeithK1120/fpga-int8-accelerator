library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity matrix_packet_controller is

    generic (
        RX_TIMEOUT_CYCLES : positive := 1200000
    );

    port (
        clk : in std_logic;
        rst : in std_logic;

        rx_data  : in std_logic_vector(7 downto 0);
        rx_valid : in std_logic;
        rx_error : in std_logic;

        tx_data  : out std_logic_vector(7 downto 0);
        tx_start : out std_logic;
        tx_busy  : in std_logic;
        tx_done  : in std_logic;

        error_led : out std_logic
    );

end matrix_packet_controller;

architecture Behavioral of matrix_packet_controller is

    type state_type is (
        WAIT_HEADER1,
        WAIT_HEADER2,
        RECEIVE_PAYLOAD,
        CHECK_CHECKSUM,
        START_COMPUTE,
        WAIT_COMPUTE,
        SEND_RESPONSE,
        DRAIN_RESPONSE
    );

    signal state : state_type := WAIT_HEADER1;

    -- Input matrix storage
    signal matrix_a : std_logic_vector(127 downto 0);
    signal matrix_b : std_logic_vector(127 downto 0);

    -- Output matrix from accelerator
    signal matrix_c : std_logic_vector(511 downto 0);

    signal rx_idx : natural range 0 to 31 := 0;
    signal tx_idx : natural range 0 to 66 := 0;

    signal rx_xor : std_logic_vector(7 downto 0);
    signal tx_xor : std_logic_vector(7 downto 0);

    signal core_start : std_logic;
    signal core_done  : std_logic;

    signal tx_byte : std_logic_vector(7 downto 0);
    signal tx_fire : std_logic;

    signal gap_count :
        natural range 0 to RX_TIMEOUT_CYCLES-1 := 0;

    signal error_reg : std_logic := '0';

begin

    ACCELERATOR: entity work.matrix_controller
        generic map (
            N => 4
        )
        port map (
            clk      => clk,
            rst      => rst,
            start    => core_start,
            matrix_a => matrix_a,
            matrix_b => matrix_b,
            busy     => open,
            done     => core_done,
            matrix_c => matrix_c
        );

    core_start <= '1' when state = START_COMPUTE
                  else '0';

    tx_fire <= '1' when state = SEND_RESPONSE
               and tx_busy = '0'
               else '0';

    tx_start <= tx_fire;
    tx_data <= tx_byte;

    error_led <= error_reg;

    -- Select the next response byte
    process(tx_idx, matrix_c, tx_xor)

        variable selected_byte :
            std_logic_vector(7 downto 0);

    begin

        selected_byte := (others => '0');

        if tx_idx = 0 then

            selected_byte := x"5A";

        elsif tx_idx = 1 then

            selected_byte := x"A5";

        elsif tx_idx = 66 then

            selected_byte := tx_xor;

        else

            for i in 0 to 63 loop

                if tx_idx = i+2 then

                    selected_byte :=
                        matrix_c(8*i+7 downto 8*i);

                end if;

            end loop;

        end if;

        tx_byte <= selected_byte;

    end process;

    -- Main packet controller
    process(clk)

        variable partial_packet : boolean;
        variable receiving      : boolean;

    begin

        if rising_edge(clk) then

            if rst = '1' then

                state <= WAIT_HEADER1;

                matrix_a <= (others => '0');
                matrix_b <= (others => '0');

                rx_idx <= 0;
                tx_idx <= 0;

                rx_xor <= (others => '0');
                tx_xor <= (others => '0');

                gap_count <= 0;
                error_reg <= '0';

            else

                partial_packet :=
                    (state = WAIT_HEADER2) or
                    (state = RECEIVE_PAYLOAD) or
                    (state = CHECK_CHECKSUM);

                receiving := partial_packet or
                             (state = WAIT_HEADER1);

                -- Timeout detection
                if partial_packet then

                    if rx_valid = '1' then

                        gap_count <= 0;

                    elsif gap_count <
                          RX_TIMEOUT_CYCLES-1 then

                        gap_count <= gap_count + 1;

                    end if;

                else

                    gap_count <= 0;

                end if;

                if rx_error = '1' then

                    error_reg <= '1';

                end if;

                -- Recover from invalid or incomplete packets
                if (receiving and rx_error = '1') or
                   (partial_packet and
                    rx_valid = '0' and
                    gap_count = RX_TIMEOUT_CYCLES-1) then

                    state <= WAIT_HEADER1;

                    rx_idx <= 0;
                    rx_xor <= (others => '0');

                    gap_count <= 0;
                    error_reg <= '1';

                else

                    case state is

                        when WAIT_HEADER1 =>

                            if rx_valid = '1' and
                               rx_data = x"A5" then

                                state <= WAIT_HEADER2;

                            end if;

                        when WAIT_HEADER2 =>

                            if rx_valid = '1' then

                                if rx_data = x"5A" then

                                    rx_idx <= 0;
                                    rx_xor <= (others => '0');

                                    state <= RECEIVE_PAYLOAD;

                                elsif rx_data /= x"A5" then

                                    state <= WAIT_HEADER1;

                                end if;

                            end if;

                        when RECEIVE_PAYLOAD =>

                            if rx_valid = '1' then

                                -- Store matrix bytes
                                for i in 0 to 15 loop

                                    if rx_idx = i then

                                        matrix_a(
                                            8*i+7 downto 8*i
                                        ) <= rx_data;

                                    elsif rx_idx = i+16 then

                                        matrix_b(
                                            8*i+7 downto 8*i
                                        ) <= rx_data;

                                    end if;

                                end loop;

                                rx_xor <= rx_xor xor rx_data;

                                if rx_idx = 31 then

                                    state <= CHECK_CHECKSUM;

                                else

                                    rx_idx <= rx_idx + 1;

                                end if;

                            end if;

                        when CHECK_CHECKSUM =>

                            if rx_valid = '1' then

                                if rx_data = rx_xor then

                                    state <= START_COMPUTE;

                                else

                                    error_reg <= '1';
                                    state <= WAIT_HEADER1;

                                end if;

                            end if;

                        when START_COMPUTE =>

                            state <= WAIT_COMPUTE;

                        when WAIT_COMPUTE =>

                            if core_done = '1' then

                                tx_idx <= 0;
                                tx_xor <= (others => '0');

                                state <= SEND_RESPONSE;

                            end if;

                        when SEND_RESPONSE =>

                            if tx_fire = '1' then

                                -- Checksum covers payload only
                                if tx_idx >= 2 and
                                   tx_idx <= 65 then

                                    tx_xor <=
                                        tx_xor xor tx_byte;

                                end if;

                                if tx_idx = 66 then

                                    state <= DRAIN_RESPONSE;

                                else

                                    tx_idx <= tx_idx + 1;

                                end if;

                            end if;

                        when DRAIN_RESPONSE =>

                            if tx_done = '1' then

                                state <= WAIT_HEADER1;

                            end if;

                    end case;

                end if;

            end if;

        end if;

    end process;

end Behavioral;
