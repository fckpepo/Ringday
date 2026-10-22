# Faltam

Faltam mostra quantos dias faltam para uma data — ou há quantos dias ela passou. O app de iPhone, o Apple Watch, os widgets e a Live Activity leem a mesma contagem. A interface segue o idioma do sistema: português (Brasil) é a língua base, com inglês, espanhol, chinês simplificado, japonês, alemão e francês.

## O que o app faz

- Contagem grande, com transição numérica e háptica. A unidade alterna entre dias, semanas e horas. No dia, o app diz “Hoje é o dia”, com confete.
- Até 3 contagens ativas de graça. Eventos passados viram “Há X dias” e não ocupam essa vaga. Cores de uma paleta fixa, emoji ou SF Symbol.
- Anel de progresso: quanto da espera já passou desde que a contagem foi criada. Numa repetição, o anel recomeça no ciclo atual.
- Widget na Tela de Início (pequeno, médio e grande), na Tela Bloqueada (circular, retangular e inline) e no StandBy. O estilo Clássico é grátis.
- Sugestões no primeiro uso: Próxima viagem, Natal, Aniversário e Fim do ano. Um toque cria.
- Importar um evento do Calendário.
- Atalhos e Siri: “Quantos dias faltam para Natal no Faltam?”. A frase leva o nome do app porque a Apple exige isso nos App Shortcuts.
- Avisos locais em 100, 50, 30, 7 e 1 dias, e no dia. O pedido de permissão acontece ao salvar uma contagem, não na abertura.
- Card para compartilhar. Grátis, com a marca “Feito com Faltam”. Desbloqueado, sem marca.

A compra única `io.mietto.faltam.unlock` libera contagens sem limite, o app e as complicações do Apple Watch, os outros estilos de widget, foto de fundo, fontes, Live Activity e Dynamic Island, alertas nos dias que você escolher, repetição anual ou mensal (29 de fevereiro e dias 31 caem no último dia do mês) e a lista de preparo. O paywall só aparece quando você pede um recurso bloqueado, por exemplo a quarta contagem. Não abre no lançamento. Não há iCloud nesta versão.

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
xcodebuild -project Faltam.xcodeproj -scheme Faltam \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Faltam' \
  CODE_SIGNING_ALLOWED=NO build

xcodebuild -project Faltam.xcodeproj -scheme FaltamWatch \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Faltam' \
  CODE_SIGNING_ALLOWED=NO build
```

Os testes ficam no scheme `Faltam`:

```bash
xcodebuild -project Faltam.xcodeproj -scheme Faltam \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -derivedDataPath '/Volumes/Mac 1Tb/Xcode/DerivedData/Faltam' \
  CODE_SIGNING_ALLOWED=NO test
```

No scheme, os argumentos `-demoData`, `-unlocked`, `-skipOnboarding` e `-onboarding` vêm desligados. Os quatro só valem em Debug.

- `-demoData` cria cinco contagens: uma em 72 dias, uma nas próximas 6 horas, uma viagem com lista de preparo (o anel começa perto de 60% da espera), um aniversário em 29 de fevereiro que se repete (perto de 65% do ciclo atual), e um Réveillon passado.
- `-unlocked` simula a compra.
- `-skipOnboarding` pula as sugestões.
- `-onboarding` força o primeiro uso.
- `-tab 0` abre Contagens e `-tab 1` abre Ajustes.
- `-screen` aceita `list`, `detail`, `editor`, `paywall`, `settings`, `onboarding`, `checklist`, `share` ou `widgets`. `share` abre o detalhe já na folha de compartilhar. `widgets` mostra a galeria dos widgets, da Live Activity e da Dynamic Island com os eventos de demonstração. No app do Watch, `-screen watchgallery` mostra as complicações.

A configuração StoreKit `Faltam.storekit` está ligada aos schemes Faltam e FaltamWatch. O produto não consumível é `io.mietto.faltam.unlock`.

## App Group e instalação ad hoc

Todos os alvos (Faltam, FaltamWatch, FaltamWidgets, FaltamWatchWidgets, FaltamKit e FaltamTests) declaram o App Group `group.io.mietto.faltam`. O iPhone grava o SwiftData, as fotos e o snapshot dos widgets nesse contêiner. O Watch não compartilha o arquivo: ele recebe as contagens pela WatchConnectivity e grava a cópia local no grupo do relógio, de onde as complicações leem.

Para instalar num aparelho com assinatura ad hoc:

1. Gere o projeto com `xcodegen generate`.
2. Abra `Faltam.xcodeproj`.
3. Mantenha `CODE_SIGN_STYLE` em Manual e `CODE_SIGN_IDENTITY` em `-`, sem time de desenvolvimento, ou troque para o seu certificado ad hoc se for distribuir um `.ipa`.
4. Confirme que o entitlement do App Group continua `group.io.mietto.faltam` em todos os alvos. Com um certificado de desenvolvimento ou ad hoc de verdade, o identificador também precisa existir no portal da Apple, no App ID de cada alvo.
5. O Watch vai embutido em `PlugIns` do app de iPhone. As complicações vão embutidas no app do Watch. O bundle delas é `io.mietto.faltam.watchkitapp.watchwidgets`, porque a extensão precisa começar com o identificador do app do relógio.

Sem assinatura (`CODE_SIGNING_ALLOWED=NO`), o simulador às vezes não entrega a pasta do App Group. Nesse caso o app avisa e usa um armazenamento só em memória. O widget deixa de ver os dados até a assinatura liberar o grupo.

As contas de data usam o calendário do aparelho. Um dia é a distância entre meias-noites, não 86400 segundos, então a virada do horário de verão não come nem inventa um dia.
