library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;

        load    : in  std_logic;
        iterate : in  std_logic;

        x_in    : in  signed(15 downto 0);
        iter    : in  integer range 1 to 16;

        result  : out signed(15 downto 0)
    );
end datapath;

architecture rtl of datapath is

    signal X, Y, Z  : signed(15 downto 0);
    signal Xn, Yn, Zn : signed(15 downto 0);

    -- 1/K ? 1.205 (Q2.14)
    constant INV_K : signed(15 downto 0) := to_signed(19745, 16);

    -- LUT[i] = atanh(2^-i), i = 1..16, Q2.14
    type lut_t is array (1 to 16) of signed(15 downto 0);
    constant LUT : lut_t := (
        1  => to_signed( 9000,16), -- atanh(2^-1)
        2  => to_signed( 4185,16),
        3  => to_signed( 2059,16),
        4  => to_signed( 1025,16),
        5  => to_signed(  512,16),
        6  => to_signed(  256,16),
        7  => to_signed(  128,16),
        8  => to_signed(   64,16),
        9  => to_signed(   32,16),
        10 => to_signed(   16,16),
        11 => to_signed(    8,16),
        12 => to_signed(    4,16),
        13 => to_signed(    2,16),
        14 => to_signed(    1,16),
        15 => to_signed(    1,16),
        16 => to_signed(    0,16)
    );

begin

    -- Registers
    process(clk, rst)
    begin
        if rst = '1' then
            X <= (others => '0');
            Y <= (others => '0');
            Z <= (others => '0');
        elsif rising_edge(clk) then
            if load = '1' then
                X <= INV_K;          -- X0 = 1/K
                Y <= (others => '0');-- Y = 0
                Z <= x_in;           -- Z0 = t
            elsif iterate = '1' then
                X <= Xn;
                Y <= Yn;
                Z <= Zn;
            end if;
        end if;
    end process;

    -- CORDIC iteration
    process(X, Y, Z, iter)
    begin
        if Z(15) = '0' then   -- Z >= 0
            Xn <= X + shift_right(Y, iter);
            Yn <= Y + shift_right(X, iter);
            Zn <= Z - LUT(iter);
        else                  -- Z < 0
            Xn <= X - shift_right(Y, iter);
            Yn <= Y - shift_right(X, iter);
            Zn <= Z + LUT(iter);
        end if;
    end process;

    -- e^t
    result <= X + Y;

end rtl;

