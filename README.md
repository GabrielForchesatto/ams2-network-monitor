# AMS2 Network Monitor

[Português](README.pt-BR.md) · Part of [AMS2 ideas for Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza)

Finds out **where** the connection failed when you are dropped from an online race: the modem, the provider, the internet, or nowhere at all. PowerShell scripts, with nothing to install.

## How it started

On 14 December I was in a lobby with 20 drivers, all with a normal ping. At 21:16 the game removed me from the session.

The logs showed that my Steam had lost its login server in that very second, and that Discord, which has nothing to do with Steam, went down with it. The internet itself was working. Finding that out meant going through log files, and it was not the first time.

So this script stands watch. Once per second it asks the modem, the provider and two addresses on the internet whether they are still answering. When Steam or Discord writes down a disconnection, the summary goes back one minute and says who had stopped.

This is what it shows for one drop: Steam fell at 20:37 and Discord fell with it. In the seconds before, the modem and the provider (provedor) still answered, but Cloudflare and Google did not (PERDIDO, lost). The last line names the suspect: the provider's network, further on. It comes from the simulated log in [`amostras`](amostras).

```text
== 19/12 20:37:31  Steam: queda 'I/O Operation Failed'
   Discord caiu junto (+2 s)
   20:37:26  modem=3 provedor=10 cloudflare=PERDIDO google=PERDIDO
   20:37:27  modem=4 provedor=10 cloudflare=PERDIDO google=PERDIDO
   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante
```

## What it does

| What | Why |
|---|---|
| **A ping per second** to the modem, the provider and two internet addresses | I was dropped in the middle of races and needed to know which part of the connection had failed |
| **Reads the Steam and Discord logs** and matches each drop with the pings of the previous minute | If both drop together with no ping lost, the connections were cut while the line was up. That is a different problem from an internet outage |
| **A plain sentence with the suspect** | The host can call the provider with a date, a time and a reason |

What I learned: when Steam loses its login server for a few seconds, Automobilista 2 removes that player from the online session, even with the internet still working. A failure of a few seconds costs the whole race.

## What Reiza could bring to the base game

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
