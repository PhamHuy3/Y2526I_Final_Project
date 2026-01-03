library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controller is
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        start   : in  std_logic;

        load    : out std_logic;
        iterate : out std_logic;
        done    : out std_logic;

        iter    : out integer range 1 to 16
    );
end controller;

architecture rtl of controller is
    type state_t is (S_IDLE, S_LOAD, S_RUN, S_DONE);
    signal state, next_state : state_t;
    signal iter_cnt : integer range 1 to 16;
begin

    iter <= iter_cnt;

    -- State register
    process(clk, rst)
    begin
        if rst = '1' then
            state    <= S_IDLE;
            iter_cnt <= 1;
        elsif rising_edge(clk) then
            state <= next_state;
            if state = S_LOAD then
                iter_cnt <= 1;
            elsif state = S_RUN then
                if iter_cnt < 16 then
                    iter_cnt <= iter_cnt + 1;
                end if;
            end if;
        end if;
    end process;

    -- FSM
    process(state, start, iter_cnt)
    begin
        load    <= '0';
        iterate <= '0';
        done    <= '0';
        next_state <= state;

        case state is
            when S_IDLE =>
                if start = '1' then
                    next_state <= S_LOAD;
                end if;

            when S_LOAD =>
                load <= '1';
                next_state <= S_RUN;

            when S_RUN =>
                iterate <= '1';
                if iter_cnt = 16 then
                    next_state <= S_DONE;
                end if;

            when S_DONE =>
                done <= '1';
                next_state <= S_IDLE;
        end case;
    end process;

end rtl;

