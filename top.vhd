library ieee;
use ieee.std_logic_1164.all;

entity dma_top is
  port (
    clk   : in  std_logic; --key0
    reset : in  std_logic; --key1
    start : in  std_logic; --key2

    src_start_addr : in  std_logic_vector(7 downto 0); --sw[7:0]
    dst_start_addr : in  std_logic_vector(7 downto 0); --sw[15:8]
    length_words   : in  std_logic_vector(7 downto 0); --sw[17:16]

    -- source memory
    src_addr : out std_logic_vector(7 downto 0); --LEDR[7:0]
    src_mode : out std_logic;
    src_dout : in  std_logic_vector(15 downto 0);

    -- destination memory
    dst_addr : out std_logic_vector(7 downto 0); --LEDR[15:8]
    dst_mode : out std_logic;
    dst_din  : out std_logic_vector(15 downto 0);

    done : out std_logic --LEDG[0]
  );
end entity;

architecture struct of dma_top is
  component dma_logic is
    port (
      clk, reset, start : in  std_logic;

      src_start_addr : in  std_logic_vector(7 downto 0);
      dst_start_addr : in  std_logic_vector(7 downto 0);
      length_words   : in  std_logic_vector(7 downto 0);

      src_addr : out std_logic_vector(7 downto 0);
      src_mode : out std_logic;
      src_dout : in  std_logic_vector(15 downto 0);

      dst_addr : out std_logic_vector(7 downto 0);
      dst_mode : out std_logic;
      dst_din  : out std_logic_vector(15 downto 0);

      done : out std_logic
    );
  end component;
begin
  U0: dma_logic
    port map (
      clk => clk,
      reset => reset,
      start => start,

      src_start_addr => src_start_addr,
      dst_start_addr => dst_start_addr,
      length_words   => length_words,

      src_addr => src_addr,
      src_mode => src_mode,
      src_dout => src_dout,

      dst_addr => dst_addr,
      dst_mode => dst_mode,
      dst_din  => dst_din,

      done => done
    );
end architecture;
