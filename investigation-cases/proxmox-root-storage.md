# Proxmox investigation · Why APT failed with room in the VM pool

**December 24, 2026 · Availability incident**

APT reported `write (28: No space left on device)` while refreshing package indexes from several repositories. Proxmox showed the VM storage pool was only 31.49% used. The host's root filesystem, however, had zero available space.

## Evidence

| Check | What it showed |
| --- | --- |
| `df -hT / /var/lib/apt/lists /var/lib/vz` | All three paths shared one 32 GiB ext4 filesystem at 100% usage. |
| `pvesm status` | The VM thin pool and local directory storage were separate allocations. The VM pool still had capacity. |
| `ls -lh /var/lib/vz/template/iso/` | Two installer images occupied about 20 GiB, including a 15 GiB Security Onion image. |

The package lists and ISO directory competed for space on the same filesystem. Free space in the VM pool could not absorb those writes. The errors across several repositories had a common local cause.

## Recovery

Clearing cached package downloads with `apt-get clean` freed only 58 MiB. Installer cleanup, including removal of the large Security Onion ISO, restored sufficient working space. The following readings come from `df -h /` on the same filesystem.

| Measurement | At failure | After cache cleanup | After installer cleanup |
| --- | ---: | ---: | ---: |
| Filesystem size | 32 GiB | 32 GiB | 32 GiB |
| Usage | 100% | 100% | 46% |
| Available | 0 | 58 MiB | 17 GiB |

Both Proxmox storage targets reported active after cleanup. Disk space recovered before any partition change.

**Limits of the evidence.** An update was reported afterward, but the output was unavailable for verification. A separate web console outage cleared after a restart. Establishing a link to disk pressure would require service errors from the same time window.

## Prevention and testing

The [root usage check](../detections/check-root-usage.sh) reads the percentage used on the host where it runs. It prints one result and returns an exit code. It runs on demand.

| Condition | Result | Exit code |
| --- | --- | ---: |
| Below 85% | OK | 0 |
| 85% through 94% | WARNING | 1 |
| 95% or higher | CRITICAL | 2 |
| Failed command or unreadable percentage | UNKNOWN | 3 |

Run the [simulated tests](../detections/test-root-usage.sh) from the repository root with Bash. These tests supply sample readings without filling a disk.

```bash
bash detections/test-root-usage.sh
```

All eight simulated cases passed, including both threshold boundaries and a failed command that still printed a percentage. A live comparison on the Proxmox host remains open.

## Follow-up

- Verify all repositories refresh with `apt-get update --error-on=any`. Check the exit status and any warnings.
- Compare `bash detections/check-root-usage.sh` with `df -h /` on the host.
- Keep large installer images on separate file storage. A later maintenance change expanded the underlying partition from 949 to 981 GiB. The last confirmed root volume was 32 GiB. Verify the proposed 64 GiB target independently with `lvs /dev/pve/root` and `df -h /`.

[Proxmox storage documentation](https://pve.proxmox.com/pve-docs/chapter-pvesm.html) · [Debian APT manual](https://manpages.debian.org/trixie/apt/apt-get.8.en.html)
