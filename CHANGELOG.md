# Changelog

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e o versionamento segue [SemVer](https://semver.org/lang/pt-BR/).

## [0.6.1] - 2026-10-22

### Alterado

- O selo da celebração fica igual ao da galeria: círculo sólido coral na contagem crescente e azul na regressiva e nas gerais, com o símbolo branco. A galeria, a celebração e o Apple Watch usam o mesmo selo.

## [0.6.0] - 2026-10-22

### Adicionado

- Ambiente do Cloud Agent do Cursor no Linux: instalação idempotente do Antigravity CLI (`agy`) e instruções de que o build e os testes de iOS ficam no Mac. O `agy` não é o caminho padrão.
- Galeria de conquistas, aberta pela lista e pelos ajustes. As marcas da contagem crescente (1, 7, 30, 100, 180, 365 dias e cada ano a partir de 2), “Chegou o dia!” e “Faltam 10 dias” são grátis. O resto aparece embaçado, com cadeado, e o toque abre o paywall.
- A avaliação roda ao abrir o app, ao voltar para o primeiro plano e na linha do tempo do widget. Se o app ficou fechado, cada marco guarda o dia em que foi cruzado. Várias conquistas de uma vez viram uma única celebração, com háptica, e sem animação de escala quando Reduzir movimento está ligado.
- O Apple Watch lista as conquistas já ganhas. Em Debug, `-screen achievements`, `-demoAchievements` e `-celebrate <id>` abrem a galeria, um conjunto de exemplo ou a celebração.

## [0.5.3] - 2026-10-22

### Corrigido

- No editor, Salvar e Cancelar entram na árvore de acessibilidade. Os identificadores ficam no próprio botão: `editor.save` e `editor.cancel`. O VoiceOver lê o rótulo localizado, como “Salvar” e “Cancelar”.
- O título do editor fica no centro da barra e reduz até 70% para caber entre Cancelar e Salvar. Ele continua o cabeçalho de navegação do VoiceOver. A contagem crescente em alemão fica “Neuer Zähler” e “Zähler ändern”. Nos outros idiomas o título é a frase natural, como “Nova contagem crescente”.

### Adicionado

- O teste do dia 0 confirma a frase “Starts today” em inglês e “Ab heute” em alemão na frase, na sentença e no rótulo de acessibilidade da linha da lista. O número grande continua “Today” e “Heute”.

## [0.5.2] - 2026-10-22

### Alterado

- No dia em que a contagem crescente começa, a frase é “Começa hoje”, em vez de “Hoje sem fumar”. O número grande pode continuar “Hoje”. A frase nova vale para a lista e o VoiceOver, o detalhe, os widgets, o Apple Watch, as complicações, o card de compartilhamento e a Live Activity.
- O editor de uma contagem crescente se chama “Nova contagem crescente” ao criar e “Editar contagem crescente” ao alterar.
- Pôr do sol, Flor e Âmbar ficam mais escuros para o texto branco passar de 4,5:1. O teste de contraste cobre cada amostra com o texto branco.

### Corrigido

- No Apple Watch, a lista rola e cada linha expõe o identificador `watch.event` com um rótulo. As contagens crescentes ficam numa seção logo depois do próximo evento. Em Debug, `-watchCountUpFirst` coloca essas linhas no topo.

## [0.5.1] - 2026-10-22

### Alterado

- No detalhe da contagem crescente, a data de início fica só na linha “Desde …”. Embaixo da barra de progresso aparece a data da próxima marca, ou quantos dias faltam para ela.
- Os estilos Mínimo, Foto e Grande ficam diferentes no paywall, nos ajustes e na galeria: tipografia, fundo liso, foto ou cor chapada. A faixa do paywall inclui uma contagem crescente, como “12 dias sem fumar”.
- As cores acompanham o ícone. O acento é o coral #B9463D no claro e #FF7366 no escuro. O coral do ícone, #FF6154, fica no desenho. O azul #1F73E6 é a segunda cor. Verde e teal saíram. As amostras antigas forest e aurora passam a navy e cyan. Testes conferem o contraste WCAG AA.

### Corrigido

- No Apple Watch, em Debug, `-screen watchgallery` mostra as complicações e `-screen detail` abre um evento. Com qualquer `-screen`, a tela de bloqueio fica de fora. Se o relógio estiver vazio, entram os dados de demonstração no idioma do sistema, inclusive em alemão. `-demoData` continua recriando esses eventos.
- O card de compartilhamento não repete o texto e pinta o número de branco. Na contagem crescente, o título não se capitaliza sozinho, e a frase deixa minúscula a primeira letra quando ela só está em maiúscula de frase. O hero do detalhe mostra o ícone do evento. A linha do paywall fala em contagens regressivas e crescentes ilimitadas. O primeiro uso inclui a sugestão “sem fumar”. Os símbolos, o campo de emoji e o seletor Tipo ganham rótulo de acessibilidade, e a confirmação de apagar usa o identificador `event.delete.confirm`.

### Adicionado

- A suíte fica em 49 testes: ida e volta do modelo e migração, persistência, limite do plano grátis, cobertura da localização, marcas, contraste e abertura do Watch.

## [0.5.0] - 2026-10-22

### Alterado

- O plano grátis passa a incluir 1 item ativo. O segundo pede o desbloqueio. Eventos passados continuam de fora da conta. Uma contagem crescente ocupa essa vaga.

### Adicionado

- Contagem crescente. Cada item é regressivo ou crescente. Na crescente, a pessoa escolhe a data de início (hoje por padrão; pode ser no passado, não no futuro). O dia inicial mostra “Hoje”. Depois, “1 dia”, “2 dias”, e o nome entra na frase, como “3 dias sem fumar”. Onde cabe, a linha de baixo é a data de início, como “Desde 10 de out. de 2026”.
- A conta usa o dia civil do fuso atual, então a virada do horário de verão não muda o número.
- Aviso aos 7, 30, 100 e 365 dias, e no aniversário de cada ano.
- A crescente aparece na lista, no detalhe, nos widgets, no Apple Watch, nas complicações, no card de compartilhamento e na Live Activity no dia de uma marca.
- Itens já salvos continuam como contagem regressiva.
- No Debug, `-demoData` inclui “sem fumar” há 12 dias. `-demoCountUpOnly` deixa só essa contagem no plano grátis. `-screen detail` abre a crescente. `-screen paywall` e `-screen addSecond` abrem o paywall do segundo item. `-editorKind countUp` abre o editor nesse modo.

## [0.4.0] - 2026-10-22

### Alterado

- Renomeação para Ringday.

## [0.3.0] - 2026-10-22

### Alterado

- O detalhe abre com a cor do evento, um anel grande com a contagem no centro, uma barra fina com a data de criação, a data do evento e a porcentagem da espera, e o seletor de unidade em vidro.
- A lista destaca a próxima contagem num card grande. As outras viram cards compactos, com o ícone na cor do evento e o número alinhado à direita.
- O primeiro uso mostra as sugestões numa grade de duas colunas, com o símbolo do app (calendário e anel).
- A lista vazia usa um estado vazio com o botão para criar a primeira contagem.
- O paywall ganha uma faixa com os estilos Mínimo, Foto e Grande, desenhados com as mesmas views dos widgets. O card vitalício continua.
- No Watch, a contagem aparece grande no fim de cada linha. O detalhe continua cabendo do 40 mm ao 49 mm.

## [0.2.0] - 2026-10-22

### Alterado

- O plano grátis inclui até 3 contagens ativas, eventos passados sem limite, todos os tamanhos de widget com os estilos Clássico e Anel, avisos em 100, 50, 30, 7 e 1 dias e no dia, confete, repetição anual e mensal, importação do Calendário, Siri, troca de unidade, anel de progresso, sugestões e o card com a marca “Feito com Faltam”.
- O desbloqueio `io.mietto.faltam.unlock` passa a incluir contagens ativas sem limite, o Apple Watch e as complicações, os estilos Mínimo, Foto e Grande, foto de fundo, as fontes Serifado e Mono, Live Activity e Dynamic Island, alertas personalizados, lista de preparo, o widget Próximas (as 3 próximas contagens) e o card sem marca. O paywall lista só isso e continua aparecendo só no momento do pedido.
- Ícone do app no iPhone e no Watch.

### Corrigido

- O texto de bloqueio do Watch cabe no 40 mm.
- A complicação e o widget em linha mostram o símbolo e a contagem, como “✈️ 45 dias”.
- O widget pequeno com horário nas próximas 24 horas mostra “5 h 28 min”, em vez de “5:28” sem unidade.
- Os nomes dos dados de demonstração seguem o idioma do app.
- O título da galeria de complicações no Watch não quebra com hífen no 40 mm.

## [0.1.1] - 2026-10-22

### Corrigido

- O primeiro uso abre em tela cheia. «Criar do zero» e «Agora não» ficam visíveis e tocáveis, sem a barra de abas por cima.
- A lista no iPhone e no Watch mostra só a contagem («Faltam 45 dias», «Hoje é o dia», «Há 295 dias»). O VoiceOver fala o nome e a contagem uma vez.
- Evento com horário nas próximas 24 horas mostra as horas e os minutos que faltam, em estilo de timer no detalhe. «Hoje é o dia» aparece quando esse horário chega, ou no dia de um evento de dia inteiro. A linha repetida «É o dia» saiu.
- Apagar saiu da barra ao lado de Voltar e foi para o menu de reticências, com confirmação.
- O card de compartilhamento abre numa folha a partir de «Compartilhar», com margem no fim do detalhe para a barra de abas. `-screen share` abre essa folha.
- O detalhe no Watch cabe sem rolar do 40 mm ao 49 mm. O número monoespaçado encolhe se precisar, o anel acompanha a tela e a unidade («dias») continua visível, inclusive em alemão.
- Temas e estilos de widget bloqueados mostram um cadeado. O toque abre a compra.
- Os dados de demonstração recuam a data de criação: o anel da viagem fica em cerca de 60% e o do aniversário em cerca de 65%.

### Adicionado

- No Debug, `-screen widgets` mostra os widgets reais (pequeno, médio, grande, circular, retangular, em linha e StandBy) em cada estilo, além da Live Activity e da Dynamic Island. `-screen watchgallery` mostra as complicações no Watch.

## [0.1.0] - 2026-10-22

### Adicionado

- Contagem no iPhone com nome, data, horário opcional, emoji ou SF Symbol e cor. O número grande alterna dias, semanas e horas. Eventos passados contam para cima. No dia, confete e háptica.
- Até 3 contagens ativas no plano grátis. O anel mostra o quanto da espera já passou.
- Widgets da Tela de Início, da Tela Bloqueada e do StandBy. Estilo Clássico grátis; Anel, Mínimo, Foto e Grande com o desbloqueio.
- Complicações no Apple Watch e o app do relógio. Sem a compra, o relógio pede para desbloquear no iPhone.
- Live Activity e Dynamic Island nas últimas 24 horas e no dia, com o desbloqueio.
- Avisos locais em 100, 50, 30, 7 e 1 dias, e no dia. Com o desbloqueio, os dias dos avisos podem ser outros.
- Repetição anual e mensal, com 29 de fevereiro e dia 31 no último dia válido do mês.
- Lista de preparo por evento.
- Sugestões no primeiro uso, importação do Calendário e atalhos da Siri.
- Card de compartilhamento. A marca “Feito com Faltam” sai com a compra única `io.mietto.faltam.unlock`.
- Português (Brasil), inglês, espanhol, chinês simplificado, japonês, alemão e francês.
- Argumentos de Debug: `-demoData`, `-unlocked`, `-skipOnboarding`, `-onboarding`, `-tab` e `-screen`.
