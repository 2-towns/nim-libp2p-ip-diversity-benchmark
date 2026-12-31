## Measures the time to check the IP of a new peer against a routing table of
## 100 peers with 20 addresses each.

import std/[monotimes, strformat, times]
import libp2p/[crypto/crypto, multiaddress, peerid, peerstore, protocols/kademlia]

const
  Calls = 100
  TablePeers = 100
  PeerAddresses = 20

proc addresses(peerIndex: int): seq[MultiAddress] =
  ## Each peer has its own IP, and a different port for each address.
  var addrs: seq[MultiAddress]
  for i in 0 ..< PeerAddresses:
    let address = &"/ip4/20.0.{peerIndex}.1/tcp/{8000 + i}"
    addrs.add(MultiAddress.init(address).expect("valid address"))
  addrs

proc main() =
  let
    rng = newRng()
    table = RoutingTable.new(PeerId.random(rng).expect("peer id").toKey())
    book = PeerStore.new(nil)[AddressBook]
    caps = KadDHTLimits.new(DefaultReplication, DefaultQuorum).diversityCaps()

  # Step 1: add peers with different IPs to the table, and their addresses to the
  # book. The table can refuse a peer, so we try until we have enough peers.
  var peerCount = 0
  while peerCount < TablePeers:
    let peerId = PeerId.random(rng).expect("peer id")
    if table.insert(peerId):
      let peerAddrs = addresses(peerCount)
      book.set(peerId, peerAddrs)
      peerCount.inc

  # Step 2: create the new peer that wants to enter the table.
  let newPeer = PeerId.random(rng).expect("peer id")
  let newPeerAddrs = addresses(TablePeers)

  # Step 3: measure the checks.
  let started = getMonoTime()
  for _ in 0 ..< Calls:
    doAssert book.hasIpDiversity(table, newPeer, newPeerAddrs, caps)
  let elapsed = getMonoTime() - started

  let perCall = elapsed.inMicroseconds().float / Calls.float / 1000.0
  echo &"hasIpDiversity: {TablePeers} peers, {PeerAddresses} addresses each, " &
    &"{perCall:.2f} ms per call"

main()
