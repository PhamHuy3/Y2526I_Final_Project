library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ExpApprox is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        start   : in  std_logic;
        x_in    : in  signed(15 downto 0);

        exp_out : out signed(15 downto 0);
        done    : out std_logic
    );
end ExpApprox;

architecture structural of ExpApprox is

    signal load_s, iterate_s : std_logic;
    signal iter_s            : integer range 1 to 16;
    signal result_s          : signed(15 downto 0);

begin

    CTRL : entity work.controller
        port map (
            clk     => clk,
            rst     => rst,
            start   => start,
            load    => load_s,
            iterate => iterate_s,
            done    => done,
            iter    => iter_s
        );

    DP : entity work.datapath
        port map (
            clk     => clk,
            rst     => rst,
            load    => load_s,
            iterate => iterate_s,
            x_in    => x_in,
            iter    => iter_s,
            result  => result_s
        );

    exp_out <= result_s;

end structural;

