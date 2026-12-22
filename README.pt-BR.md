# AMS2 Monitor de Rede

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Descobre **onde** a conexão falhou quando você cai de uma corrida online: no modem, no provedor, na internet ou em lugar nenhum. São scripts de PowerShell, sem nada para instalar.

## Como começou

Em 14 de dezembro eu estava num lobby com 20 pilotos, todos com ping normal. Às 21h16 o jogo me tirou da sessão.

Os registros mostraram que a minha Steam tinha perdido o servidor de login naquele mesmo segundo, e que o Discord, que não tem nada a ver com a Steam, caiu junto. A internet em si estava funcionando. Descobrir isso exigiu vasculhar arquivos de registro, e não era a primeira vez.

Então este script fica de vigia. Uma vez por segundo, ele pergunta ao modem, ao provedor e a dois endereços da internet se ainda estão respondendo. Quando a Steam ou o Discord anota uma desconexão, o resumo volta um minuto e diz quem tinha parado.

É isto que ele mostra para uma queda: o Steam caiu às 20:37 e o Discord caiu junto. Nos segundos antes, o modem e o provedor ainda respondiam, mas a Cloudflare e o Google não. A última linha dá o suspeito: a rede do provedor, mais adiante. Veio do registro simulado de [`amostras`](amostras).

```text
== 19/12 20:37:31  Steam: queda 'I/O Operation Failed'
   Discord caiu junto (+2 s)
   20:37:26  modem=3 provedor=10 cloudflare=PERDIDO google=PERDIDO
   20:37:27  modem=4 provedor=10 cloudflare=PERDIDO google=PERDIDO
   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante
```

## O que ele faz

| O quê | Por quê |
|---|---|
| **Um ping por segundo** para o modem, o provedor e dois endereços da internet | Eu caía no meio da corrida e precisava saber qual parte da conexão tinha falhado |
| **Lê os registros do Steam e do Discord** e junta cada queda com os pings do minuto anterior | Se os dois caem juntos sem nenhum ping perdido, as conexões foram cortadas com a linha de pé. É um problema diferente de ficar sem internet |
| **Uma frase simples com o suspeito** | Quem hospeda pode ligar para o provedor com data, hora e motivo |

O que aprendi: quando o Steam perde o servidor de login por alguns segundos, o Automobilista 2 tira esse piloto da sessão online, mesmo com a internet funcionando. Uma falha de poucos segundos custa a corrida inteira.

## O que a Reiza poderia levar para o jogo base

1. **Tolerância a quedas curtas do Steam**: manter o piloto na sessão por 30 a 60 segundos enquanto o Steam entra de novo, já que os dados da corrida não dependem desse login.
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
