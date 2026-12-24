# SOC Log Analysis Detection Lab

## Overview

- **Collect logs** from various sources.
- **Analyze** the logs to identify abnormalities and threats.
- **Visualize** the findings for better clarity and response.
- **Collaborate** with stakeholders to enhance security measures. 
- **Implement** ongoing monitoring and alerts for future incidents.

## Lab investigations

| Lab | Verified finding |
| --- | --- |
| [Proxmox storage recovery](investigation-cases/proxmox-root-storage.md) | Root usage fell from 100% to 46% after installer cleanup. The [Bash check](detections/check-root-usage.sh) passed [eight simulated tests](detections/test-root-usage.sh). |
| [pfSense LAN mapping](lab-setup/proxmox-network.md) | Reassigned the firewall LAN to the Windows bridge and verified the saved mapping. DHCP and connectivity tests are pending. |

## Setup Instructions

Follow the instructions outlined below to set up the lab environment...
