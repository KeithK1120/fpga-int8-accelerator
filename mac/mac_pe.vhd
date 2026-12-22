library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mac_pe is
    port (
        clk     : in std_logic;
        rst     : in std_logic;
        en      : in std_logic;

        a_in    : in signed(7 downto 0);
        b_in    : in signed(7 downto 0);

        a_out   : out signed(7 downto 0);
        b_out   : out signed(7 downto 0);

        acc_out : out signed(31 downto 0)
    );
end mac_pe;

architecture Behavioral of mac_pe is

    signal acc_reg : signed(31 downto 0);

    attribute use_dsp : string;
    attribute use_dsp of acc_reg : signal is "yes";

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if rst = '1' then

                acc_reg <= (others => '0');
                a_out <= (others => '0');
                b_out <= (others => '0');

            elsif en = '1' then

                acc_reg <= acc_reg +
                           resize(a_in * b_in, 32);

                a_out <= a_in;
                b_out <= b_in;

            end if;

        end if;
    end process;

    acc_out <= acc_reg;

end Behavioral;
