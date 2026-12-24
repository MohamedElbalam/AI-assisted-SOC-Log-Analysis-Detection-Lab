# Why Windows and the pfSense LAN are on different bridges

**December 24, 2026 · Diagnosis confirmed, connectivity test pending**

Windows 11 shares `vmbr2` with pfSense **OPT1**. The firewall's **LAN** is on `vmbr1`. These bridges are separate virtual switches, so a DHCP broadcast from Windows cannot reach the LAN interface directly.

## How the mapping was verified

1. In Proxmox, `qm config 100` showed that the Windows adapter uses `vmbr2`. The network entries in `qm config 108` placed firewall adapter `net1` on `vmbr1` and `net2` on `vmbr2`.
2. The pfSense console identified WAN as `vtnet0`, LAN as `vtnet1` and OPT1 as `vtnet2`.
3. In the pfSense shell, the `ether` value from `ifconfig vtnet1` matched the MAC address of Proxmox `net1`. This confirmed the LAN mapping independently of the interface numbers.
4. At inspection, `vtnet1` reported `no carrier`, a link-local IPv6 address and no IPv4 address. A disconnected virtual adapter could explain the link state. The output alone cannot identify the cause.
5. The `ether` value from `ifconfig vtnet2` matched VM 108 `net2`. The console assigns `vtnet2` to OPT1. The virtual link showed `status: active`, but the flags lacked `UP` and no IPv4 address was shown. Link detection alone does not prove the interface can serve clients.
6. The `ether` value from `ifconfig vtnet0` matched VM 108 `net0` on the management bridge. WAN showed `no carrier`, a link-local IPv6 address and no IPv4 address. This is consistent with the VM adapter’s disconnected setting. It says nothing about the host management link.

## Observed connections

| Proxmox bridge | Physical port | Connected adapters | Finding |
| --- | --- | --- | --- |
| `vmbr0` | `eno1` | Host management and VM 108 `net0` | Confirmed pfSense WAN on `vtnet0`. The VM adapter was disconnected at inventory and showed no carrier at inspection. |
| `vmbr1` | `eno2` | VM 108 `net1` | Confirmed pfSense LAN on `vtnet1`. No carrier at inspection. |
| `vmbr2` | None | VM 108 `net2` and VM 100 `net0` | Confirmed pfSense OPT1 on `vtnet2`. Windows shares the same internal bridge. |

```mermaid
flowchart TD
    X["pfSense WAN · vtnet0"] --- Y["VM 108 · net0"]
    Y -.- Z["vmbr0 · host management · eno1"]
    L["pfSense LAN · vtnet1"] --- A["VM 108 · net1"]
    A --- B["vmbr1 · physical port eno2"]
    O["pfSense OPT1 · vtnet2"] --- U["VM 108 · net2"]
    U --- C["vmbr2 · internal switch"]
    C --- W["Windows 11 · VM 100"]
```

The dotted line marks the firewall adapter explicitly disconnected in the Proxmox inventory. All links show configuration only. Traffic tests are pending.

## Proposed change · pending

Keep Proxmox management on `vmbr0`. Leave the firewall’s `net0` disconnected and unassigned. Assign WAN to `vtnet1` on `vmbr1` with its uplink disconnected during configuration. Assign LAN to `vtnet2` on `vmbr2`, where Windows is already connected. This design requires no changes to the host bridges. Check for existing OPT1 settings before retiring that role. Verify the destination of `eno2` and the firewall policy before reconnecting WAN.

## What would demonstrate a working lab LAN?

- [x] Match the pfSense LAN interface to its Proxmox adapter and bridge.
- [x] Confirm which firewall interface shares the Windows bridge.
- [x] Verify WAN and distinguish the disconnected VM adapter from host management.
- [ ] Keep external adapters disconnected while establishing the internal LAN. Preserve host management access.
- [ ] Confirm the intended LAN uses `vmbr2` and a subnet distinct from management. Verify its gateway address and DHCP scope.
- [ ] On Windows, use `ipconfig /all` to compare the lease, DHCP server and default gateway with pfSense. Test gateway reachability.
- [ ] Verify firewall rules and test isolation from the management network before enabling access from other lab clients.

## Evidence handling

This record summarizes the Proxmox inventory, host bridge configuration, pfSense console and interface output. Raw screenshots, MAC addresses and device identifiers are omitted.

[Netgate interface assignment guide](https://docs.netgate.com/pfsense/en/latest/install/assign-interfaces.html)
