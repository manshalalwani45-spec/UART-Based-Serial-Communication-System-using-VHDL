TESTBENCH
--defining all the libraries--
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--enetity defination--
entity tb_UART_Integration is
end tb_UART_Integration;

architecture Simulation of tb_UART_Integration is
    constant CLK_PERIOD : time := 10 ns;
    constant CLKS_PER_BIT : positive := 10;
    constant BIT_PERIOD : time := CLK_PERIOD * CLKS_PER_BIT;
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal tx_start : std_logic := '0'; -- requests transmission
    signal tx_data : std_logic_vector(7 downto 0) := (others => '0'); --supplies the byte
    signal tx, rx, tx_busy, rx_busy, rx_ready, framing_error : std_logic;
    signal rx_data : std_logic_vector(7 downto 0); -- shows the received byte
    signal finished : boolean := false;
    -- The testbench changes inputs on falling clock edges,
    -- different from the rising edges where the UART module samples them.
begin
    clock_process : process
    begin
        while not finished loop
            clk <= '0'; wait for CLK_PERIOD/2;
            clk <= '1'; wait for CLK_PERIOD/2;
        end loop;
        wait;
    end process;

    rx <= tx; -- LOOPBACK:connects transmitter output directly to receiver input
    DUT : entity work.UART_Integration --Device Undr Test
        generic map (CLKS_PER_BIT => CLKS_PER_BIT)
        port map (
            clk => clk, reset => reset,
            tx_start => tx_start, tx_data => tx_data,
            rx => rx, tx => tx,
            tx_busy => tx_busy, rx_busy => rx_busy,
            rx_data => rx_data, rx_ready => rx_ready,
            framing_error => framing_error
        );

    stimulus : process
        procedure send_and_check(constant value : std_logic_vector(7 downto 0)) is
        begin
            -- Drive inputs on falling edges, away from DUT sampling edges.
            wait until falling_edge(clk);
            assert tx_busy = '0' report "TX was unexpectedly busy" severity failure;
            tx_data <= value;
            tx_start <= '1';
            wait until falling_edge(clk);
            tx_start <= '0';

            wait until rx_ready = '1' for 12 * BIT_PERIOD;
            assert rx_ready = '1' report "RX timeout" severity failure;
            assert rx_data = value report "Received byte does not match TX byte" severity failure;
            assert framing_error = '0' report "Invalid stop bit" severity failure;

            -- RX completes near the stop-bit center, before TX finishes it.
            if tx_busy = '1' then
                wait until tx_busy = '0' for 2 * BIT_PERIOD;
            end if;
            assert tx_busy = '0' report "TX did not finish" severity failure;
            wait for BIT_PERIOD;
            assert rx_ready = '0' report "rx_ready did not clear" severity failure;
        end procedure;
    begin
        wait for 5 * CLK_PERIOD;
        wait until falling_edge(clk);
        reset <= '0';
        wait for 2 * CLK_PERIOD;

        send_and_check(x"B2");
        send_and_check(x"55");
        send_and_check(x"00");
        send_and_check(x"FF");

        report "PASS: All four UART loopback bytes received correctly" severity note;
        finished <= true;
        wait;
    end process;
end Simulation;