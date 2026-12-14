########################################################################################
#                                    NODE DEFINITIONS
#
# Define your fleet as a list of node entries. Each entry supports:
#
#   Required:
#     - name            : Node type (e.g., "lighthouse-geth-super", "bootnode")
#     - count           : Number of instances
#     - cloud           : "digitalocean" or "hetzner"
#
#   Optional:
#     - validator_start : First validator index (default: 0)
#     - validator_end   : Last validator index (default: 0)
#     - size            : Instance size override (provider-specific)
#     - region          : Region override (digitalocean) or location (hetzner)
#     - supernode       : Force supernode=true/false (auto-detected from name)
#     - builder_start   : First builder index (buildoor nodes only). Exposes a
#                         builder_index=N server tag and inventory var per instance.
#
# Examples:
#   { name = "bootnode", count = 1, cloud = "digitalocean" }
#   { name = "lighthouse-geth-super", count = 2, cloud = "hetzner", validator_start = 0, validator_end = 200 }
#   { name = "mev-relay", count = 1, cloud = "hetzner", size = "ccx53" }
#
########################################################################################

variable "nodes" {
  description = "List of node definitions for the devnet"
  # 7 EL x 5 CL, the set tested together in kurtosis on 2026-12-14. Every EL runs
  # under two different CLs and no CL holds more than 3/14 = 21% of stake, so any
  # single CL splitting off leaves finality intact. Not deployed: grandine (no Heze
  # implementation), silver (no image), ethlambda (untested pairing, add post-launch).
  default = [
    { name = "bootnode", count = 1, cloud = "digitalocean" },
    { name = "lighthouse-geth", count = 1, cloud = "digitalocean", supernode = true, validator_start = 0, validator_end = 75 },
    { name = "prysm-geth", count = 1, cloud = "digitalocean", supernode = true, validator_start = 75, validator_end = 150 },
    { name = "teku-besu", count = 1, cloud = "digitalocean", supernode = true, validator_start = 150, validator_end = 225 },
    { name = "lodestar-besu", count = 1, cloud = "digitalocean", supernode = true, validator_start = 225, validator_end = 300 },
    { name = "prysm-nethermind", count = 1, cloud = "digitalocean", supernode = true, validator_start = 300, validator_end = 375 },
    { name = "nimbus-nethermind", count = 1, cloud = "digitalocean", supernode = true, validator_start = 375, validator_end = 450 },
    { name = "lodestar-reth", count = 1, cloud = "digitalocean", supernode = true, validator_start = 450, validator_end = 525 },
    { name = "lighthouse-reth", count = 1, cloud = "digitalocean", supernode = true, validator_start = 525, validator_end = 600 },
    { name = "nimbus-erigon", count = 1, cloud = "digitalocean", supernode = true, validator_start = 600, validator_end = 675 },
    { name = "teku-erigon", count = 1, cloud = "digitalocean", supernode = true, validator_start = 675, validator_end = 750 },
    { name = "lighthouse-ethrex", count = 1, cloud = "digitalocean", supernode = true, validator_start = 750, validator_end = 825 },
    { name = "lodestar-ethrex", count = 1, cloud = "digitalocean", supernode = true, validator_start = 825, validator_end = 900 },
    { name = "teku-nimbusel", count = 1, cloud = "digitalocean", supernode = true, validator_start = 900, validator_end = 975 },
    { name = "prysm-nimbusel", count = 1, cloud = "digitalocean", supernode = true, validator_start = 975, validator_end = 1050 },
  ]

  validation {
    condition = alltrue([
      for n in var.nodes :
      try(n.validator_start, 0) >= 0 && try(n.validator_start, 0) <= try(n.validator_end, 0)
    ])
    error_message = "Each node must satisfy 0 <= validator_start <= validator_end. Omit both fields (or set both to 0) for nodes without validators."
  }

  validation {
    condition = alltrue(flatten([
      for i, a in var.nodes : [
        for j, b in var.nodes :
        i >= j ||
        try(a.validator_end, 0) == 0 ||
        try(b.validator_end, 0) == 0 ||
        try(a.validator_end, 0) <= try(b.validator_start, 0) ||
        try(b.validator_end, 0) <= try(a.validator_start, 0)
      ]
    ]))
    error_message = "Validator ranges overlap between nodes. Each [validator_start, validator_end) interval must be disjoint from every other node's interval."
  }
}

