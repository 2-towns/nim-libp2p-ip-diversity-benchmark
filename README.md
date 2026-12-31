# nim-libp2p IP diversity benchmark

This benchmark compares `hasIpDiversity` on `master` and with [nim-libp2p#3780](https://github.com/vacp2p/nim-libp2p/pull/3780).

## Problem

When a new peer wants to enter the Kademlia routing table, [`hasIpDiversity`](https://github.com/vacp2p/nim-libp2p/blob/63d1ac0ed39e32052941bd8941b416482e4ae474/libp2p/protocols/kademlia/ip_diversity.nim#L115) compares its IP with the IPs of the peers in the table. For each new peer, it [parses all the addresses of these peers again](https://github.com/vacp2p/nim-libp2p/blob/63d1ac0ed39e32052941bd8941b416482e4ae474/libp2p/protocols/kademlia/ip_diversity.nim#L63).

This runs on the event loop: during the call, the node doesn't read the network and doesn't answer its peers.

In a Logos Storage node with libp2p 2.5.0, one call took up to 104 ms, with 59 peers and about 74 addresses per peer.

The PR saves the public IP of each address [in a cache](https://github.com/vacp2p/nim-libp2p/blob/1bd62df891fb85c1837347475d7d0bdee19e1bdc/libp2p/peerstore.nim#L99), so the next calls don't parse the address again.

## Results

Average time of one call, over 100 calls, with Nim 2.4.4 on Linux amd64:

| Routing table | `master` | PR 3780 |
|---|---|---|
| 100 peers, 20 addresses each | 23.68 ms | 0.71 ms |
| 59 peers, 64 addresses each | 50.05 ms | 1.62 ms |

The second case is close to the Logos Storage node. It uses 64 addresses because the address book keeps [at most 64 addresses per peer](https://github.com/vacp2p/nim-libp2p/blob/63d1ac0ed39e32052941bd8941b416482e4ae474/libp2p/peerstore.nim#L252).

A DHT response can contain several new peers, and there is one call for each. For 20 new peers in the second case, the calls would take about 1 s in total on `master`, and about 30 ms with the PR. This is computed from the table, not measured.

## Limits

- The gain is small when the table has few peers, or when the peers have few addresses.
- The benchmark measures only `hasIpDiversity`. It doesn't show if the DHT lookups or the downloads are faster in a real node.

## Run

```bash
nimble -l -y run
```

By default, it measures `master`. To measure the PR, change the `requires` line of libp2p in `ip_diversity_benchmark.nimble`, then run it again.
