library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mac_selftest is
    port (
        clk      : in std_logic;
        pass_led : out std_logic;
        fail_led : out std_logic
    );
end mac_selftest;

architecture Behavioral of mac_selftest is

    type state_type is (
        ISSUE,
        CHECK_RESULT,
        PASSED,
        FAILED
    );

    signal state : state_type := ISSUE;

    type test_vector is record
        rst_val : std_logic;
        en_val  : std_logic;
        a       : integer range -128 to 127;
        b       : integer range -128 to 127;
        exp_acc : integer;
        exp_a   : integer range -128 to 127;
        exp_b   : integer range -128 to 127;
    end record;

    type test_array is array (natural range <>)
        of test_vector;

    constant TESTS : test_array(0 to 9) := (
        ('1', '0',    0,    0,     0,    0,    0),
        ('0', '1',    3,    4,    12,    3,    4),
        ('0', '1',   -5,    6,   -18,   -5,    6),
        ('0', '1',   -7,   -2,    -4,   -7,   -2),
        ('0', '1',    0,  127,    -4,    0,  127),
        ('0', '1', -128, -128, 16380, -128, -128),
        ('0', '1', -128,  127,   124, -128,  127),
        ('0', '0',   99,   99,   124, -128,  127),
        ('1', '1',   99,   99,     0,    0,    0),
        ('0', '1',    2,    3,     6,    2,    3)
    );

    signal test_idx : integer range 0 to 9 := 0;

    signal rst : std_logic;
    signal en  : std_logic;

    signal a_in  : signed(7 downto 0);
    signal b_in  : signed(7 downto 0);
    signal a_out : signed(7 downto 0);
    signal b_out : signed(7 downto 0);

    signal acc_out : signed(31 downto 0);

begin

    DUT: entity work.mac_pe
        port map (
            clk     => clk,
            rst     => rst,
            en      => en,
            a_in    => a_in,
            b_in    => b_in,
            a_out   => a_out,
            b_out   => b_out,
            acc_out => acc_out
        );

    a_in <= to_signed(TESTS(test_idx).a, 8);
    b_in <= to_signed(TESTS(test_idx).b, 8);

    rst <= TESTS(test_idx).rst_val
           when state = ISSUE else '0';

    en <= TESTS(test_idx).en_val
          when state = ISSUE else '0';

    process(clk)
    begin

        if rising_edge(clk) then

            case state is

                when ISSUE =>

                    state <= CHECK_RESULT;

                when CHECK_RESULT =>

                    if acc_out /= to_signed(
                        TESTS(test_idx).exp_acc, 32
                    ) or a_out /= to_signed(
                        TESTS(test_idx).exp_a, 8
                    ) or b_out /= to_signed(
                        TESTS(test_idx).exp_b, 8
                    ) then

                        state <= FAILED;

                    elsif test_idx = TESTS'high then

                        state <= PASSED;

                    else

                        test_idx <= test_idx + 1;
                        state <= ISSUE;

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
