# nim-libp2p IP diversity benchmark

This benchmark measures `hasIpDiversity` before and after [nim-libp2p#3780](https://github.com/vacp2p/nim-libp2p/pull/3780), which caches the public IP of each address in the address book.

`hasIpDiversity` runs each time a new peer wants to enter the Kademlia routing table. The benchmark fills a table with 100 peers and 20 addresses each, calls `hasIpDiversity` 100 times for a new peer, and shows the average time of one call.

On `master`, each call parses all the addresses. With the PR, only the first call parses them, and the next ones read the IPs from the cache.

## Results

With Nim 2.4.4 on Linux amd64:

| Version | Time per call |
|---|---|
| `master` (`63d1ac0ed`) | 27.70 ms |
| PR 3780 (`1bd62df89`) | 0.92 ms |

## Run it

```bash
nimble -l -y run
```

By default, it uses the commit of `master` the PR is based on. To measure the PR, change the `requires` line of libp2p in `ip_diversity_benchmark.nimble`, then run it again.
