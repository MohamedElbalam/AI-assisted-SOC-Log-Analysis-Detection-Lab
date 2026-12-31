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
| [pfSense LAN and Windows DHCP](lab-setup/proxmox-network.md) | Windows 11 booted after a missing driver ISO blocked startup. The DHCP lease matched the pfSense LAN, gateway and DNS settings. |

## Setup Instructions

Follow the instructions outlined below to set up the lab environment...
