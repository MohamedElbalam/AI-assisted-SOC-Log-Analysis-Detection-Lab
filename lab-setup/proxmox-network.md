# Why Windows and the pfSense LAN are on different bridges

**December 24, 2026 · Diagnosis confirmed, connectivity test pending**

Windows 11 and pfSense are both connected to `vmbr2`, but the firewall's **LAN** interface is on `vmbr1`. The distinction matters because a DHCP broadcast from Windows stays on its virtual switch unless another service forwards it. A shared bridge with the wrong firewall interface will not put Windows on the intended LAN.

## How the mapping was verified

1. In Proxmox, `qm config 100` showed that the Windows adapter uses `vmbr2`. The network entries in `qm config 108` placed firewall adapter `net1` on `vmbr1` and `net2` on `vmbr2`.
2. The pfSense console identified WAN as `vtnet0`, LAN as `vtnet1` and OPT1 as `vtnet2`.
3. In the pfSense shell, the `ether` value from `ifconfig vtnet1` matched the MAC address of Proxmox `net1`. This confirmed the LAN mapping independently of the interface numbers.
4. At inspection, `vtnet1` reported `no carrier`, a link-local IPv6 address and no IPv4 address. A disconnected virtual adapter could explain the link state. The output alone cannot identify the cause.

## Observed connections

| Proxmox bridge | Physical port | Connected adapters | Finding |
| --- | --- | --- | --- |
| `vmbr0` | `eno1` | Host management and VM 108 `net0` | The firewall adapter was marked disconnected at inventory. Host management uses this bridge. |
| `vmbr1` | `eno2` | VM 108 `net1` | Confirmed pfSense LAN on `vtnet1`. No carrier at inspection. |
| `vmbr2` | None | VM 108 `net2` and VM 100 `net0` | Internal bridge for the Windows lab. The guest role of `net2` still needs a MAC match. |

```mermaid
flowchart TD
    L["pfSense LAN · vtnet1"] --- A["VM 108 · net1"]
    A --- B["vmbr1 · physical port eno2"]
    U["VM 108 · net2 · guest role pending"] --- C["vmbr2 · internal switch"]
    C --- W["Windows 11 · VM 100"]
```

The diagram shows bridge membership at inspection. A line does not establish that traffic passed.

## What would demonstrate a working lab LAN?

- [x] Match the pfSense LAN interface to its Proxmox adapter and bridge.
- [ ] Match `vtnet2` and `vtnet0` to the remaining adapters before changing assignments.
- [ ] Keep external adapters disconnected while establishing the internal LAN. Preserve host management access.
- [ ] Confirm the intended LAN uses `vmbr2` and a subnet distinct from management. Verify its gateway address and DHCP scope.
- [ ] On Windows, use `ipconfig /all` to compare the lease, DHCP server and default gateway with pfSense. Test gateway reachability.
- [ ] Verify firewall rules and test isolation from the management network before enabling access from other lab clients.

## Evidence handling

This record summarizes the Proxmox inventory, host bridge configuration, pfSense console and interface output. Raw screenshots, MAC addresses and device identifiers are omitted.

[Netgate interface assignment guide](https://docs.netgate.com/pfsense/en/latest/install/assign-interfaces.html)
