--define:release
--define:"chronicles_log_level=WARN"

# Same memory management as nim-libp2p
--mm:refc

# begin Nimble config (version 2)
when withDir(thisDir(), system.fileExists("nimble.paths")):
  include "nimble.paths"
# end Nimble config
