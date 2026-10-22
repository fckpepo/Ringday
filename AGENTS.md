# Ringday

## Cursor Cloud specific instructions

A VM do Cloud Agent é Linux. Aqui não dá para compilar nem testar o iOS; isso é feito no Mac por quem revisa.

- Código e mensagens de commit em português.
- Atualize o `CHANGELOG.md` em toda mudança.
- Nunca faça commit de `HANDOFF.md`.
- Toda mudança entra por pull request.
- O projeto Xcode é gerado com XcodeGen a partir de `project.yml`. O `postGenCommand` chama `Scripts/patch_watch_embed.sh`. No Mac, rode `xcodegen generate`.

`agy` não é o padrão. Faça o trabalho você mesmo. Use `agy -p` só quando o Gemini, via `agy`, for claramente o melhor modelo para aquela tarefa específica (por exemplo, uma tarefa em que o Gemini se destaca). Nos outros casos, não chame o `agy`.

A autenticação do `agy` usa o Runtime Secret `GEMINI_API_KEY`, já definido no painel. Nunca grave, imprima ou registre o valor.
