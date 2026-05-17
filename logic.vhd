library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dma_logic is
  port (
    clk   : in  std_logic;
    reset : in  std_logic;
    start : in  std_logic;
	 
    src_start_addr : in  std_logic_vector(7 downto 0);
    dst_start_addr : in  std_logic_vector(7 downto 0);
    length_words   : in  std_logic_vector(7 downto 0);
	 
    -- source memory interface
    src_addr : out std_logic_vector(7 downto 0);
    src_mode : out std_logic;                    -- 0=read, 1=write
    src_dout : in  std_logic_vector(15 downto 0);

    -- destination memory interface
    dst_addr : out std_logic_vector(7 downto 0);
    dst_mode : out std_logic;                    -- 0=read, 1=write
    dst_din  : out std_logic_vector(15 downto 0);

    done : out std_logic
  );
end entity;

architecture rtl of dma_logic is
  signal step      : unsigned(1 downto 0) := (others => '0'); -- 0..3
  signal src_addr_r: unsigned(7 downto 0) := (others => '0');
  signal dst_addr_r: unsigned(7 downto 0) := (others => '0');
  signal words_r   : unsigned(7 downto 0) := (others => '0');
  signal data_r    : std_logic_vector(15 downto 0) := (others => '0');
  signal done_r    : std_logic := '0';
  signal running   : std_logic := '0';

  constant ADDR_STEP : unsigned(7 downto 0) := to_unsigned(2, 8); -- step=2
begin
  src_addr <= std_logic_vector(src_addr_r);
  dst_addr <= std_logic_vector(dst_addr_r);
  dst_din  <= data_r;
  done     <= done_r;

  src_mode <= '0' when running = '0' else
              '0' when step = "00" else  -- STEP0: read source
              '0';

  dst_mode <= '0' when running = '0' else
              '1' when step = "10" else  -- STEP2: write dest
              '0';

  process(clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        step       <= (others => '0');
        src_addr_r <= (others => '0');
        dst_addr_r <= (others => '0');
        words_r    <= (others => '0');
        data_r     <= (others => '0');
        done_r     <= '0';
        running    <= '0';

      else
        if done_r = '1' then
          null;

        else
          if (start = '1') and (running = '0') then
            src_addr_r <= unsigned(src_start_addr);
            dst_addr_r <= unsigned(dst_start_addr);
            words_r    <= unsigned(length_words);
            step       <= (others => '0');
            running    <= '1';

          elsif running = '1' then
            if words_r = 0 then
              done_r  <= '1';
              running <= '0';

            else
              case step is
                when "00" =>
                  step <= "01";

                when "01" =>
                  data_r <= src_dout;
                  step   <= "10";

                when "10" =>
                  step <= "11";

                when others =>
                  src_addr_r <= src_addr_r + ADDR_STEP;
                  dst_addr_r <= dst_addr_r + ADDR_STEP;

                  if words_r = 1 then
                    words_r <= (others => '0');
                    done_r  <= '1';
                    running <= '0';
                    step    <= (others => '0');
                  else
                    words_r <= words_r - 1;
                    step    <= "00";
                  end if;
              end case;
            end if;
          end if;
        end if;
      end if;
    end if;
  end process;

end architecture;
