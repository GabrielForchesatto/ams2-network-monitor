# AMS2 Monitor de Rede

[English](README.md) · Parte de [Ideias de AMS2 para a Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza/blob/main/README.pt-BR.md)

Descobre **onde** a conexão falhou quando você cai de uma corrida online: no modem, no provedor, na internet ou em lugar nenhum. São scripts de PowerShell, sem nada para instalar.

## O que resolve

Quando a Steam perde o servidor de login por alguns segundos, o Automobilista 2 tira o piloto da sessão online, mesmo com a internet funcionando. O monitor acompanha cada trecho da conexão e mostra qual deles falhou no momento da queda.

É isto que ele mostra para uma queda: o Steam caiu às 20:37 e o Discord caiu junto. Nos segundos antes, o modem e o provedor ainda respondiam, mas a Cloudflare e o Google não. A última linha dá o suspeito: a rede do provedor, mais adiante. Veio do registro simulado de [`amostras`](amostras).

```text
== 19/12 20:37:31  Steam: queda 'I/O Operation Failed'
   Discord caiu junto (+2 s)
   20:37:26  modem=3 provedor=10 cloudflare=PERDIDO google=PERDIDO
   20:37:27  modem=4 provedor=10 cloudflare=PERDIDO google=PERDIDO
   -> modem e provedor responderam, so a internet falhou: rede do provedor mais adiante
```

## Recursos

| Recurso | Descrição |
|---|---|
| **Um ping por segundo** | Modem, provedor e dois endereços da internet |
| **Registros da Steam e do Discord** | Cada queda é comparada com os pings do minuto anterior |
| **Trecho provável da falha** | Uma frase para cada queda. Se nenhum ping se perdeu, ela indica conexões cortadas com a internet funcionando |

## Sugestões para o jogo base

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
