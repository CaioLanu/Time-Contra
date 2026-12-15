---
name: run
description: Use para preparar o toolchain e rodar o app no celular, no emulador ou na web contra o Supabase local.
---

# Run

## Toolchain

As versões estão fixadas em `mise.toml`: Flutter, Java (Temurin 17, para o build Android), Supabase CLI e Deno.
`mise install` na raiz instala todas. O Android SDK fica fora do mise; o `flutter doctor` diz o que falta.

Numa máquina sem Android Studio, o `cmdline-tools` baixado do índice `repository2-3.xml` é antigo e o
`avdmanager` falha com "No device found". Depois de baixar, rode `sdkmanager "cmdline-tools;latest"`, apague o
`latest` antigo e renomeie `latest-2` para `latest`. O emulador também pede cerca de 7,4 GB livres em disco
com `disk.dataPartition.size=2G` no `config.ini` do AVD.

## Supabase local

`supabase start`, com o Docker rodando. O `supabase status` mostra a URL da API e a `PUBLISHABLE_KEY`.

## O app

1. Copie o `.env.example` para `.env` e preencha as duas variáveis. No emulador Android, a URL é
   `http://10.0.2.2:54321`, porque o `127.0.0.1` do emulador é o próprio emulador.
2. Rode `flutter run --dart-define-from-file=.env`.
3. Na web, acrescente sempre `-d chrome --web-port 8125`. O `supabase/config.toml` só aceita
   `http://127.0.0.1:8125` como destino do link de confirmação de e-mail; em outra porta, o link não volta para
   o app.
