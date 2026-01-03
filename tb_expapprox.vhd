library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity tb_expapprox is
end tb_expapprox;

architecture sim of tb_expapprox is

    -- Clock
    constant CLK_PERIOD : time := 10 ns;

    signal clk   : std_logic := '0';
    signal rst   : std_logic := '1';
    signal start : std_logic := '0';

    -- DUT signals
    signal x_in    : signed(15 downto 0);
    signal exp_out : signed(15 downto 0);
    signal done    : std_logic;

    -- REAL signals for waveform
    signal t_real   : real;
    signal exp_real : real;
    signal exp_ref  : real;

    -- Q2.14 ? REAL
    function q14_to_real(x : signed(15 downto 0)) return real is
    begin
        return real(to_integer(x)) / 16384.0;
    end function;

    -- REAL ? Q2.14
    function real_to_q14(x : real) return signed is
        variable tmp : integer;
    begin
        tmp := integer(x * 16384.0);
        return to_signed(tmp, 16);
    end function;

begin

    -- Clock generator
    clk <= not clk after CLK_PERIOD/2;

    -- DUT
    DUT : entity work.ExpApprox
        port map (
            clk     => clk,
            rst     => rst,
            start   => start,
            x_in    => x_in,
            exp_out => exp_out,
            done    => done
        );

    -- Convert to REAL for waveform
    t_real   <= q14_to_real(x_in);
    exp_real <= q14_to_real(exp_out);
    exp_ref  <= exp(t_real);

    -- Stimulus process
    stim_proc : process
        variable t_val : real;
    begin
        -- Reset
        rst <= '1';
        wait for 3*CLK_PERIOD;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Sweep t from -1.5 to +1.5, step 0.3
        t_val := -1.5;
        while t_val <= 1.5001 loop
            x_in <= real_to_q14(t_val);

            start <= '1';
            wait for CLK_PERIOD;
            start <= '0';

            wait until done = '1';
            wait for 2*CLK_PERIOD;

            t_val := t_val + 0.3;
        end loop;

        wait;
    end process;

end sim;
