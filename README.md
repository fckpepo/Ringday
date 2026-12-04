# Ringday

Repositório: https://github.com/fckpepo/Ringday

Ringday mostra quantos dias faltam para uma data, há quantos dias ela passou, ou há quantos dias uma contagem crescente está em andamento. O app de iPhone, o Apple Watch, os widgets e a Live Activity leem a mesma contagem. A interface segue o idioma do sistema: português (Brasil) é a língua base, com inglês, espanhol, chinês simplificado, japonês, alemão e francês.

## Metadados da App Store

- Título: Ringday: Countdown Widgets
- Subtítulo: Watch the wait fill up

## O que o app faz

- Contagem grande, com transição numérica e háptica. A unidade alterna entre dias, semanas e horas. No dia, o app diz “Hoje é o dia”, com confete.
- Até 1 item ativo de graça, regressivo ou crescente. Eventos passados viram “Há X dias” e não ocupam essa vaga. Uma contagem crescente ocupa. Cores de uma paleta fixa, emoji ou SF Symbol.
- Contagem crescente: a data de início é hoje ou um dia anterior. O dia inicial mostra “Hoje”. Depois, “1 dia”, “2 dias”, com o nome na frase (“3 dias sem fumar”). Onde cabe, a linha de baixo é a data de início (“Desde 10 de out. de 2026”). Avisos aos 7, 30, 100 e 365 dias, e no aniversário de cada ano.
- Anel de progresso: quanto da espera já passou desde que a contagem foi criada. Numa repetição, o anel recomeça no ciclo atual.
- Widget na Tela de Início (pequeno, médio e grande), na Tela Bloqueada (circular, retangular e inline) e no StandBy. Os estilos Clássico e Anel são grátis.
- Sugestões no primeiro uso: Próxima viagem, Natal, Aniversário e Fim do ano. Um toque cria.
- Importar um evento do Calendário.
- Atalhos e Siri: “Quantos dias faltam para Natal no Ringday?”. A frase leva o nome do app porque a Apple exige isso nos App Shortcuts.
- Avisos locais em 100, 50, 30, 7 e 1 dias, e no dia. O pedido de permissão acontece ao salvar uma contagem, não na abertura.
- Card para compartilhar. Grátis, com a marca “Feito com Ringday”. Desbloqueado, sem marca.

A repetição anual e mensal faz parte do plano grátis. 29 de fevereiro e o dia 31 caem no último dia válido do mês.

## Grátis vs Pro

A compra única é `io.mietto.ringday.pro`. O paywall só aparece num momento natural: o segundo item ativo, um estilo ou tema bloqueado, a lista de preparo, a Live Activity, alertas personalizados ou o widget Próximas. Não abre no lançamento. Não há iCloud nesta versão.

| | Grátis | Pro |
| --- | --- | --- |
| Itens ativos | Até 1 (regressiva ou crescente) | Sem limite |
| Eventos passados | Sem limite | Sem limite |
| Tamanhos de widget | Início, Tela Bloqueada e StandBy | Os mesmos |
| Estilos de widget | Clássico e Anel | Também Mínimo, Foto e Grande |
| Avisos | 100, 50, 30, 7, 1 dias e no dia | Dias escolhidos por você |
| Confete no dia | Sim | Sim |
| Repetição anual e mensal | Sim | Sim |
| Importar do Calendário | Sim | Sim |
| Siri e Atalhos | Sim | Sim |
| Dias, semanas e horas | Sim | Sim |
| Anel de progresso | Sim | Sim |
| Sugestões no primeiro uso | Sim | Sim |
| Card de compartilhamento | Com “Feito com Ringday” | Sem marca |
| Apple Watch | — | App e complicações |
| Foto de fundo | — | Widgets e card |
| Temas | Padrão | Serifado e Mono |
| Live Activity e Dynamic Island | — | Sim |
| Lista de preparo | — | Sim |
| Widget Próximas | — | As 3 próximas contagens |
| Conquistas | Marcas da contagem crescente (1, 7, 30, 100, 180, 365 dias e cada ano a partir de 2), “Chegou o dia!” e “Faltam 10 dias” | Galeria completa: antecedência de 100, 365 e 1000 dias, “Faltam 100/30 dias”, “Falta 1 dia”, primeira contagem, primeiro dia, 5 e 10 eventos, recorrente por um ano, widget, primeiro compartilhamento e 7 dias seguidos |

O relógio, sem a compra, mostra “Desbloqueie no iPhone”. A compra é conferida pelo StoreKit no relógio e também chega pelo WatchConnectivity. As fotos ficam no iPhone.

## Requisitos

- Xcode 27. O app exige iOS 18 e watchOS 11. No iOS 26 e no watchOS 26 os controles usam Liquid Glass; nas versões anteriores, botões com borda e materiais do sistema.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Gerar e compilar

Na pasta do repositório:

```bash
xcodegen generate
```

O projeto usa assinatura manual com identidade ad hoc (`CODE_SIGN_IDENTITY` igual a `-`) e não exige `DEVELOPMENT_TEAM`. Para o simulador:

```bash
xcodebuild -project Ringday.xcodeproj -scheme Ringday \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Ringday' \
  CODE_SIGNING_ALLOWED=NO build

xcodebuild -project Ringday.xcodeproj -scheme RingdayWatch \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Ringday' \
  CODE_SIGNING_ALLOWED=NO build
```

Os testes ficam no scheme `Ringday`:

```bash
xcodebuild -project Ringday.xcodeproj -scheme Ringday \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Ringday' \
  CODE_SIGNING_ALLOWED=NO test
```

No scheme, os argumentos `-demoData`, `-demoCountUpOnly`, `-unlocked`, `-skipOnboarding` e `-onboarding` vêm desligados. Eles só valem em Debug. O scheme do Watch inclui `-demoData` e `-demoCountUpOnly`.

- `-demoData` recria as seis contagens no idioma do app, mesmo que já exista algo salvo: formatura em 72 dias, consulta nas próximas 6 horas, próxima viagem com lista de preparo (o anel começa perto de 60% da espera), aniversário da Ana em 29 de fevereiro (perto de 65% do ciclo atual), Réveillon passado e a contagem crescente “sem fumar”, iniciada há 12 dias.
- `-demoCountUpOnly` apaga o que estiver salvo e deixa só essa contagem crescente, no plano grátis, com a vaga única ocupada.
- `-unlocked` simula a compra.
- `-skipOnboarding` pula as sugestões.
- `-onboarding` força o primeiro uso.
- `-tab 0` abre Contagens e `-tab 1` abre Ajustes.
- `-editorKind countUp` (ou `countdown`) abre um evento novo já nesse modo. Use com `-screen editor`.
- `-screen` aceita `list`, `detail`, `editor`, `paywall`, `addSecond`, `settings`, `onboarding`, `checklist`, `share` ou `widgets`. `detail` abre a contagem crescente quando ela existe. `paywall` e `addSecond` abrem o paywall do segundo item grátis, com o texto do limite de 1. `share` abre o detalhe já na folha de compartilhar. `widgets` mostra a galeria dos widgets, da Live Activity e da Dynamic Island com os eventos de demonstração. No app do Watch, `-demoData` recria as contagens no idioma do relógio. `-screen watchgallery` mostra as complicações e `-screen detail` abre um evento. Qualquer `-screen` pula a tela de bloqueio; se não houver eventos, os dados de demonstração entram sozinhos. Isso vale para alemão (`-AppleLanguages "(de)"`) e para os outros idiomas do app.

A configuração StoreKit `Ringday.storekit` está ligada aos schemes Ringday e RingdayWatch. O produto não consumível é `io.mietto.ringday.pro`.

## App Group e instalação ad hoc

Todos os alvos (Ringday, RingdayWatch, RingdayWidgets, RingdayWatchWidgets, RingdayKit e RingdayTests) declaram o App Group `group.io.mietto.ringday`. O iPhone grava o SwiftData, as fotos e o snapshot dos widgets nesse contêiner. O Watch não compartilha o arquivo: ele recebe as contagens pela WatchConnectivity e grava a cópia local no grupo do relógio, de onde as complicações leem.

Para instalar num aparelho com assinatura ad hoc:

1. Gere o projeto com `xcodegen generate`.
2. Abra `Ringday.xcodeproj`.
3. Mantenha `CODE_SIGN_STYLE` em Manual e `CODE_SIGN_IDENTITY` em `-`, sem time de desenvolvimento, ou troque para o seu certificado ad hoc se for distribuir um `.ipa`.
4. Confirme que o entitlement do App Group continua `group.io.mietto.ringday` em todos os alvos. Com um certificado de desenvolvimento ou ad hoc de verdade, o identificador também precisa existir no portal da Apple, no App ID de cada alvo.
5. O Watch vai embutido em `PlugIns` do app de iPhone. As complicações vão embutidas no app do Watch. O bundle delas é `io.mietto.ringday.watchkitapp.watchwidgets`, porque a extensão precisa começar com o identificador do app do relógio.

Sem assinatura (`CODE_SIGNING_ALLOWED=NO`), o simulador às vezes não entrega a pasta do App Group. Nesse caso o app avisa e usa um armazenamento só em memória. O widget deixa de ver os dados até a assinatura liberar o grupo.

As contas de data usam o calendário do aparelho. Um dia é a distância entre meias-noites, não 86400 segundos, então a virada do horário de verão não come nem inventa um dia.

## Licença

Licenciado sob a GNU AGPL-3.0 — veja LICENSE.
