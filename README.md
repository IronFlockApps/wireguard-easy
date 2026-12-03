![WireGuard VPN: Fix the PLC without driving to the plant. The client list of a gateway shows two service laptops connected, with their traffic, and the buttons to create a client or download its config.](https://storage.googleapis.com/reswarm-images/prod/wireguard-vpn-hero-cb052a2bfa2d.jpg)

WireGuard VPN lets your engineers reach the PLCs, HMIs and servers behind an IronFlock gateway from their own laptop or phone. They connect with the standard WireGuard app and then work with TIA Portal, Codesys or a machine's web page as if they were on site. The plant needs no public IP address and no port forwarding.

## From the call to the PLC

A packaging line stops on Saturday, and the engineer who knows its program is at home. She switches on WireGuard on her laptop, opens TIA Portal and connects to the PLC by its IP address. Nothing has to be changed on the PLC. Her browser and other programs keep using her own internet connection if you limit her VPN access to the machine's address.

Back at the plant, the board shows that she is connected and how much data she has transferred.

## Give someone access

Open the gateway on the board. Its page contains the Web UI of wg-easy, the open-source WireGuard server this app runs. Create a client for each laptop or phone, then download its configuration, show the QR code to a phone or send a one-time link.

A service technician who needs access for a week can get a client with an expiry date. When someone leaves or loses a laptop, disable or delete that one client. Everyone else stays connected.

![The wg-easy Web UI with four example clients, half in its light and half in its dark theme. Each client has its VPN address, a switch to disable it, and buttons to edit it, show its QR code, download its configuration or create a one-time link. One client shows its current traffic.](https://github.com/wg-easy/wg-easy/raw/v15.5.0/assets/screenshot.png)

## See every gateway

The board lists the VPN gateways of all your sites, with the state of each one and who is connected now. Open a gateway to see its clients, their traffic over the last 24 hours and the latest events.

If a connection fails, the gateway's **Checks** tab shows what is wrong and how to fix it. You can also ask the IronFlock assistant, “Why does Anna's laptop not connect?” or “Will it reach 192.168.0.123?”. It runs the same checks on the gateway.

## Set up a gateway

1. Install the app on a gateway in the machine network and grant **privileged access**. The app needs it to create the VPN interface and forward traffic.
2. Open the gateway on the board and sign in to the Web UI with the **Admin Username** and **Admin Password** from the app's parameters. Change the password right away.
3. On the gateway's **Settings** tab, set which addresses new clients reach through the VPN. The default sends all of a laptop's traffic through the plant.
4. Create a client, load its configuration into the WireGuard app and connect. The client turns **CONNECTED** on the gateway's **Clients** tab.

## Reach only the machine

A client's **Allowed IPs** decide which traffic goes through the VPN. To reach a machine and keep the laptop's normal internet connection (a split tunnel), enter the VPN's own network and the machine's address:

| Allowed IPs | What goes through the VPN |
| --- | --- |
| `10.8.0.0/24, 192.168.0.123/32` | One machine, 192.168.0.123 |
| `10.8.0.0/24, 192.168.0.0/24` | The whole machine network 192.168.0.x |
| `0.0.0.0/0, ::/0` (default) | Everything, including web browsing |

Set this on the client in the Web UI, then download its configuration again. The setting is part of the file. The default on the gateway's **Settings** tab applies to clients you create afterwards.

- Enter single machines with `/32` where you can. If the home or office network also uses 192.168.0.x, an entry for the whole range conflicts with it.
- Connect to a PLC by its **IP address**. The “Accessible devices” search in TIA Portal doesn't work through the VPN.
- If the gateway's connection to the machine network isn't `eth0`, change the interface device in the Web UI.

Allowed IPs are stored on the laptop, so they don't stop someone from changing them. To enforce which machines a client can reach, turn on wg-easy's per-client firewall in the Web UI.

## App parameters

Set these before the first start. Except for the last two, they apply **only on the first start**. Change them in the Web UI after that.

| Parameter | Default | What it sets |
| --- | --- | --- |
| Admin Username | `admin` | First admin account, at least 2 characters |
| Admin Password | `wireguard1234` | Its password, at least 12 characters |
| DNS Server clients will use | `1.1.1.1` | DNS servers for clients, separated by commas |
| Allowed IPs clients will use | `0.0.0.0/0, ::/0` | First default for new clients. Change it later on the gateway's **Settings** tab. |
| VPN IPv4 subnet | `10.8.0.0/24` | Network of the VPN. Change it only if your network already uses 10.8.0.x. |
| VPN IPv6 subnet | `fdcc:ad94:bacf:61a4::cafe:0/112` | Not used while IPv6 is disabled |
| Disable IPv6 | `true` | Applies on every start |
| Allow insecure HTTP access | `false` | Allows sign-in over plain HTTP, for access in the local network. Applies on every start. |

The app sets the public address that clients connect to (**Host** and **Port** in the Web UI) and corrects it if you edit it. When the address changes, the gateway's **Events** tab shows `endpoint_changed`, and clients have to download their configuration again.

## If a client can't connect

1. Open the gateway's **Checks** tab and fix the first **PROBLEM** in the list.
2. **No connection at all:** make sure the client has its latest configuration. Some company networks block outgoing UDP. Try a mobile hotspot.
3. **Connected, but the machine doesn't answer:** ping the gateway at `10.8.0.1`. If that fails, the client's Allowed IPs lack the VPN's own network. If it works, check that they include the machine and that the gateway itself can reach it.

## Requirements and security

The gateway needs Linux on amd64 or 64-bit ARM, with WireGuard support in its kernel. Current Linux kernels have it. 32-bit ARM isn't supported. Laptops and phones need the WireGuard app for Windows, macOS, Linux, iOS or Android.

Opening the Web UI remotely requires an IronFlock sign-in with access to the device, then the wg-easy sign-in, unless you make its port public. The VPN port itself is reachable from the internet. WireGuard answers only devices that hold a valid client key.

## License

This app packages [wg-easy](https://github.com/wg-easy/wg-easy) and is licensed under AGPL-3.0-only. Its [source code](https://github.com/IronFlockApps/wireguard-easy) is on GitHub.

This project is not affiliated, associated, authorized, endorsed by, or in any way officially connected with Jason A. Donenfeld, ZX2C4 or Edge Security. “WireGuard” and the “WireGuard” logo are registered trademarks of Jason A. Donenfeld.
