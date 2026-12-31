# Connecting Windows 11 to the pfSense LAN

**December 24, 2026 · Windows boot, DHCP and local gateway reachability verified**

Windows 11 and the pfSense LAN now share the internal switch `vmbr2`. After a firewall restart, the pfSense console showed the expected LAN address on `vtnet2`. Windows booted and received a DHCP lease from that address. Windows received ping replies from the pfSense LAN address. Internet access, DNS resolution and network isolation remain untested.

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

## Windows startup recovery

Proxmox initially stopped VM 100 from starting because its virtual CD drive referenced a missing VirtIO driver ISO. The `media=cdrom` field in `qm config 100` identified the device as an optical drive. The proposed fix was to eject the missing image while retaining the drive. The subsequent Windows desktop and `ipconfig /all` output confirmed that the VM booted and the VirtIO Ethernet adapter worked.

## DHCP evidence

The Windows adapter address matched VM 100's configured adapter. The table omits device identifiers and uses only the final IPv4 octet within the private lab subnet.

| Windows observation | Interpretation |
| --- | --- |
| DHCP enabled, lease obtained and expiry recorded | Windows obtained a dynamic lease. |
| Client address ending in `.101` with a `/24` mask | The client is on the intended LAN and falls inside the planned `.100`–`.200` range. One lease cannot establish both configured pool boundaries. |
| DHCP server, default gateway and DNS server all ending in `.1` | All three addresses matched the pfSense LAN address. |

## Local connectivity test

The operator ran `ping` from Windows 11 to the pfSense LAN address and reported replies. Both endpoints are on the same /24 network. The request crossed the virtual switch and ended at the firewall itself. The response returned to Windows without using the WAN.

The last pfSense console showed no WAN address. A local ping by IP does not exercise DNS or forwarding to an external network, and it cannot establish whether firewall rules isolate the lab from the home network.

## Verification checklist

- [x] Match all three VM adapters to pfSense interfaces.
- [x] Confirm LAN and Windows share the same bridge after the firewall reload.
- [x] Confirm the pfSense LAN address after restart and boot Windows 11.
- [x] Compare the Windows lease, DHCP server and default gateway in `ipconfig /all` with the pfSense settings.
- [x] Verify the gateway is reachable from Windows using ICMP echo requests.
- [ ] Confirm the physical uplink and firewall policy before enabling WAN. Test isolation from the home and management networks separately.

The public record omits raw screenshots, device identifiers and MAC addresses.

[Netgate interface assignment guide](https://docs.netgate.com/pfsense/en/latest/install/assign-interfaces.html) · [pfSense console menu](https://docs.netgate.com/pfsense/en/latest/config/console-menu.html)
