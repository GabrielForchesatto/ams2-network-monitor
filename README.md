# AMS2 Network Monitor

[Português](README.pt-BR.md) · Part of [AMS2 ideas for Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza)

Finds out **where** the connection failed when you are dropped from an online race: the modem, the provider, the internet, or nowhere at all. PowerShell scripts, with nothing to install.

## What it solves

When Steam loses its login server for a few seconds, Automobilista 2 removes the driver from the online session, even with the internet working. The monitor follows each part of the connection and shows which one failed at the moment of the drop.

This is what it shows for one drop: Steam fell at 20:37 and Discord fell with it. In the seconds before, the modem and the provider (provedor) still answered, but Cloudflare and Google did not (PERDIDO, lost). The last line names the suspect: the provider's network, further on. It comes from the simulated log in [`amostras`](amostras).

```text
== 19/12 20:37:31  Steam: queda 'I/O Operation Failed'
   Discord caiu junto (+2 s)
   20:37:26  modem=3 provedor=10 cloudflare=PERDIDO google=PERDIDO
   20:37:27  modem=4 provedor=10 cloudflare=PERDIDO google=PERDIDO
   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante
```

## Features

| Feature | Description |
|---|---|
| **A ping per second** | Modem, provider and two internet addresses |
| **Steam and Discord logs** | Each drop is compared with the pings of the previous minute |
| **Likely point of failure** | One sentence for each drop. If no ping was lost, it points to connections cut while the internet was working |

## Suggestions for the base game

1. **Tolerance to short Steam drops**: keep the driver in the session for 30 to 60 seconds while Steam logs back in, since the race data does not depend on that login.
2. **Return to the same session** with position, laps and fuel after a short drop.
3. A message saying what failed (Steam, the host or the driver's connection) in place of a generic return to the menu.

## Download

[Source code (zip)](https://github.com/GabrielForchesatto/ams2-network-monitor/releases/latest) in Releases is the whole project. There is no .exe: they are readable PowerShell scripts. The same monitor, with a screen, is in [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## How to use

1. Open `iniciar.bat`. It finds the modem and the provider by itself and records to `dados`, in the background, until you open `parar.bat`.
2. After a drop, open `resumo.bat`.

With the sample:

```powershell
.\resumo.ps1 -Pasta .\amostras
```

## Good to know

- The log has your modem's and your provider's IP addresses. Check it before sending it to anyone.
- It only pings and reads the Steam and Discord logs on your PC.

## Licence

[MIT](LICENSE). Community project, not affiliated with Reiza Studios. Automobilista 2 and its trademarks belong to their owners.
