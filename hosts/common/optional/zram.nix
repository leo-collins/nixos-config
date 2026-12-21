{ ... }:

# Enable zram
# zram stores swap pages in compressed RAM. Disk swap is optional.
# NOTE: use of both zram and zswap is not recommended

{
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    # Size the swap device at half of RAM. Memory is allocated on demand.
    memoryPercent = 50;
    # Prefer zram over lower-priority disk swap.
    priority = 100;
  };
}
