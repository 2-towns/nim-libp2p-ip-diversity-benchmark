version = "0.1.0"
author = "2-towns"
description = "Benchmark of the IP diversity check of nim-libp2p"
license = "MIT"
bin = @["bench_kad_ip_diversity"]

requires "nim >= 2.2.14"

# master, without the cache
requires "https://github.com/vacp2p/nim-libp2p#63d1ac0ed39e32052941bd8941b416482e4ae474"

# PR 3780, with the cache
# requires "https://github.com/vacp2p/nim-libp2p#1bd62df891fb85c1837347475d7d0bdee19e1bdc"
