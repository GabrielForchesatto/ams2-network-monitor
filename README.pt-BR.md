# AMS2 Monitor de Rede

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Descobre **onde** a conexão falhou quando um lobby online cai: no modem, no provedor, na internet ou em lugar nenhum. São scripts de PowerShell, sem nada para instalar.

```text
== 19/12 20:37:31  Steam: queda 'I/O Operation Failed'
   Discord caiu junto (+2 s)
   20:37:26  modem=3 provedor=10 cloudflare=PERDIDO google=PERDIDO
   20:37:27  modem=4 provedor=10 cloudflare=PERDIDO google=PERDIDO
   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante
```

*Do registro simulado em [`amostras`](amostras).*

## O que fiz e por quê

| O quê | Por quê |
|---|---|
| **Um ping por segundo** para o modem, o provedor e dois endereços da internet | Os meus lobbies caíam no meio da corrida e eu precisava saber qual parte da conexão tinha falhado |
| **Lê os registros do Steam e do Discord** e junta cada queda com os pings do minuto anterior | Se os dois caem juntos sem nenhum ping perdido, as conexões foram cortadas com a linha de pé. É um problema diferente de ficar sem internet |
| **Uma frase simples com o suspeito** | Quem hospeda pode ligar para o provedor com data, hora e motivo |

O que aprendi: quando o Steam perde o servidor de login por alguns segundos, o Automobilista 2 fecha a sessão online, mesmo com a internet funcionando. Uma falha curta acaba com a corrida de todo mundo.

## O que a Reiza poderia levar para o jogo base

1. **Tolerância a quedas curtas do Steam**: manter a sessão por 30 a 60 segundos enquanto o Steam entra de novo, já que os dados da corrida não dependem desse login.
2. **Voltar para a mesma sessão** com posição, voltas e combustível depois de uma queda curta.
3. Uma mensagem dizendo o que falhou (o Steam, o anfitrião ou a conexão do piloto) no lugar de uma volta genérica ao menu.

## Download

O [Source code (zip)](https://github.com/GabrielForchesatto/ams2-network-monitor/releases/latest) em Releases é o projeto inteiro. Não há .exe: são scripts de PowerShell que dá para ler. O mesmo monitor, com tela, está no [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## Como usar

1. Abra o `iniciar.bat`. Ele acha o modem e o provedor sozinho e grava em `dados`, em segundo plano, até você abrir o `parar.bat`.
2. Depois de uma queda, abra o `resumo.bat`.

Com a amostra:

```powershell
.\resumo.ps1 -Pasta .\amostras
```

## Bom saber

- O registro tem os endereços IP do seu modem e do seu provedor. Confira antes de mandar para alguém.
- Ele só faz ping e lê os registros do Steam e do Discord no seu PC.

## Licença

[MIT](LICENSE). Projeto da comunidade, sem ligação com a Reiza Studios. Automobilista 2 e as suas marcas pertencem aos seus donos.
