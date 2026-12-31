# nim-libp2p IP diversity benchmark

When a new peer wants to enter the Kademlia routing table, `hasIpDiversity` compares its IP with the IPs of all the peers in the table. On `master`, it [parses all their addresses](https://github.com/vacp2p/nim-libp2p/blob/63d1ac0ed39e32052941bd8941b416482e4ae474/libp2p/protocols/kademlia/ip_diversity.nim#L63) each time, and this blocks the event loop.

[nim-libp2p#3780](https://github.com/vacp2p/nim-libp2p/pull/3780) keeps the IPs in a cache.

## Results

Average time of one call:

| Routing table | `master` | PR 3780 |
|---|---|---|
| 100 peers, 20 addresses each | 23.68 ms | 0.71 ms |
| 59 peers, 64 addresses each | 50.05 ms | 1.62 ms |

The second case is close to a real Logos Storage node. There is one call for each new peer: with 20 new peers, `master` would block the event loop for about 1 second in total, and the PR for about 30 ms.

## Run

```bash
nimble -l -y run
```

The times change a bit between runs. To get a median, run it 10 times:

```bash
for i in $(seq 10); do ./bench_kad_ip_diversity; done
```

It measures `master`. To measure the PR, change the libp2p version in `ip_diversity_benchmark.nimble`.
