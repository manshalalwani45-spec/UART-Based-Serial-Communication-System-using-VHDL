library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity UART_Integration is
    generic (
        CLKS_PER_BIT : positive := 868
        -- Bit duration in clk cycles. At 100 MHz, 868 gives about 115200 baud.
    );
    port (
        clk, reset : in std_logic;
        -- clk: System clock that drives the circuit
        -- reset: Active-HIGH Initializes the tx and rx
 
        tx_start : in std_logic;
        -- Requests a transmission; Pulse HIGH for one clk cycle when tx_busy is LOW.
 
        tx_data : in std_logic_vector(7 downto 0);
        -- Eight-bit byte to transmit
 
        rx : in std_logic;
        -- Serial input; Incoming serial data
 
        tx : out std_logic;
        -- Serial output; Outgoing serial data
 
        tx_busy, rx_busy : out std_logic;
        -- tx_busy: HIGH while transmitting a frame
        -- rx_busy: HIGH while checking or receiving a frame
 
        rx_data : out std_logic_vector(7 downto 0);
        -- Most recently received valid byte
 
        rx_ready, framing_error : out std_logic
        -- rx_ready: One-clock pulse when a valid byte is available.
        -- framing_error: One-clock pulse when the stop bit is LOW.
    );
end UART_Integration;

--The architecture describes how the module works internally.
architecture RTL of UART_Integration is

-- RTL is the architecture's name. It stands for Register Transfer Level.
 
-- define internal signals and types.

    -- This creates the receiver's finite state machine, or FSM.
    type rx_state_type is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
    signal rx_state : rx_state_type := IDLE;
 
    signal tx_active : std_logic := '0';
    signal tx_frame : std_logic_vector(9 downto 0) := (others => '1');
    -- Frame index 0 = start; 1..8 = data bits 0..7; 9 = stop.
    signal tx_index : integer range 0 to 9 := 0;
    signal tx_count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal rx_count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal rx_index : integer range 0 to 7 := 0;
    signal rx_shift : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_meta, rx_sync : std_logic := '1';
begin
    -- Allow enough clocks per bit for synchronization and center sampling.
    assert CLKS_PER_BIT >= 8
        report "CLKS_PER_BIT must be at least 8" severity failure;

    tx <= tx_frame(tx_index) when tx_active = '1' else '1';
    tx_busy <= tx_active;
    rx_busy <= '0' when rx_state = IDLE else '1';

    -- Synchronize the incoming serial signal to the system clock.
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                rx_meta <= '1';
                rx_sync <= '1';
            else
                rx_meta <= rx;
                rx_sync <= rx_meta;
            end if;
        end if;
    end process;

    -- TRANSMITTER: latch a complete frame, then hold each bit for exactly
    -- CLKS_PER_BIT clock cycles. Requests while busy are ignored.
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                tx_active <= '0';
                tx_frame <= (others => '1');
                tx_index <= 0;
                tx_count <= 0;
            elsif tx_active = '0' then
                tx_count <= 0;
                tx_index <= 0;
                if tx_start = '1' then
                    tx_frame <= '1' & tx_data & '0';
                    tx_active <= '1';
                end if;
            elsif tx_count = CLKS_PER_BIT-1 then
                tx_count <= 0;
                if tx_index = 9 then
                    tx_active <= '0'; -- The full stop-bit interval is complete.
                else
                    tx_index <= tx_index + 1;
                end if;
            else
                tx_count <= tx_count + 1;
            end if;
        end if;
    end process;

    -- RECEIVER: detect LOW, validate the start near its center, then sample
    -- each data bit and the stop bit one full bit interval apart.
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                rx_state <= IDLE;
                rx_count <= 0;
                rx_index <= 0;
                rx_shift <= (others => '0');
                rx_data <= (others => '0');
                rx_ready <= '0';
                framing_error <= '0';
            else
                rx_ready <= '0';       -- Default LOW makes a one-clock pulse.
                framing_error <= '0';
                case rx_state is
                    when IDLE =>
                        rx_count <= 0;
                        rx_index <= 0;
                        if rx_sync = '0' then
                            rx_state <= START_BIT;
                        end if;
                    when START_BIT =>
                        if rx_count = CLKS_PER_BIT/2-1 then
                            rx_count <= 0;
                            if rx_sync = '0' then
                                rx_state <= DATA_BITS;
                            else
                                rx_state <= IDLE; -- Reject a short LOW glitch.
                            end if;
                        else
                            rx_count <= rx_count + 1;
                        end if;
                    when DATA_BITS =>
                        if rx_count = CLKS_PER_BIT-1 then
                            rx_count <= 0;
                            rx_shift(rx_index) <= rx_sync;
                            if rx_index = 7 then
                                rx_state <= STOP_BIT;
                            else
                                rx_index <= rx_index + 1;
                            end if;
                        else
                            rx_count <= rx_count + 1;
                        end if;
                    when STOP_BIT =>
                        if rx_count = CLKS_PER_BIT-1 then
                            rx_count <= 0;
                            rx_state <= IDLE;
                            if rx_sync = '1' then
                                rx_data <= rx_shift;
                                rx_ready <= '1';
                            else
                                framing_error <= '1';
                                -- Keep the previous rx_data on an invalid frame.
                            end if;
                        else
                            rx_count <= rx_count + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end RTL;
