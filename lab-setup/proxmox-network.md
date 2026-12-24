# Connecting Windows 11 to the pfSense LAN

**December 24, 2026 · Interface reassignment verified**

Windows 11 and the pfSense LAN now share the internal switch `vmbr2`. The pfSense console reported a successful configuration reload and listed WAN on `vtnet1` and LAN on `vtnet2`. Neither row showed an IP address. DHCP, gateway reachability and network isolation remain untested.

## What changed

| Bridge | Physical port | Firewall adapter | Before | After |
| --- | --- | --- | --- | --- |
| `vmbr0` | `eno1` | `net0` / `vtnet0` | WAN | Unassigned in pfSense. Proxmox keeps its management bridge. |
| `vmbr1` | `eno2` | `net1` / `vtnet1` | LAN | WAN. Upstream connectivity unverified. |
| `vmbr2` | None | `net2` / `vtnet2` | OPT1 | LAN, sharing the bridge with Windows 11 (VM 100). |

```mermaid
flowchart TD
    M["eno1"] --- A["vmbr0"] --- H["Proxmox management"]
    P["eno2"] --- B["vmbr1"] -.- F["pfSense WAN · vtnet1"]
    L["pfSense LAN · vtnet2"] --- C["vmbr2 · internal switch"] --- W["Windows 11 · VM 100"]
```

The diagram shows configured connections. The dotted WAN link is reserved for later upstream testing.

## Diagnosis and change

1. Windows was on `vmbr2`, while the original pfSense LAN was on `vmbr1`. A DHCP broadcast from Windows would stay on its own virtual switch unless relayed.
2. The network entries from `qm config 100` and `qm config 108` showed the Proxmox bridge assignments. Matching the `ether` values from `ifconfig vtnet0`, `ifconfig vtnet1` and `ifconfig vtnet2` to VM 108’s adapters established the guest mapping.
3. In pfSense console option 1, the operator skipped VLAN creation, assigned WAN to `vtnet1` and LAN to `vtnet2`, and left the optional interface blank. Windows stayed on its original bridge.
4. The console confirmed the new assignments after reload. OPT1 no longer appeared. No changes to the host management bridge were required.

## Verification checklist

- [x] Match all three VM adapters to pfSense interfaces.
- [x] Confirm LAN and Windows share the same bridge after the firewall reload.
- [ ] Configure and verify a static LAN address and DHCP scope on a subnet separate from management.
- [ ] Compare the Windows lease, DHCP server and default gateway in `ipconfig /all` with the pfSense settings.
- [ ] Verify the gateway is reachable from Windows.
- [ ] Confirm the physical uplink and firewall policy before enabling WAN. Test isolation from the home and management networks separately.

The public record omits raw screenshots, device identifiers and MAC addresses.

[Netgate interface assignment guide](https://docs.netgate.com/pfsense/en/latest/install/assign-interfaces.html) · [pfSense console menu](https://docs.netgate.com/pfsense/en/latest/config/console-menu.html)
