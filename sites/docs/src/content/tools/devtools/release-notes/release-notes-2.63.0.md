---
ia-translate: true
title: Notas de lançamento do DevTools 2.63.0
shortTitle: Notas de lançamento 2.63.0
breadcrumb: 2.63.0
showToc: false
---

A versão 2.63.0 do Dart e Flutter DevTools
inclui as seguintes mudanças, entre outras melhorias gerais.
Para saber mais sobre o DevTools, confira a
[visão geral do DevTools](/tools/devtools).

## Atualizações gerais {:#general-updates}

* Tratadas falhas de rede ao buscar os metadados de pesquisa sem uma exceção
  não tratada. - [#8562](https://github.com/flutter/devtools/issues/8562)
* Reutilizados source maps entre relatórios de erro, em vez de buscá-los e
  analisá-los repetidamente. - [#10084](https://github.com/flutter/devtools/pull/10084)
* Adicionada orientação para executar `flutter attach` quando um app Flutter em
  modo debug não consegue avaliar expressões e uma tela disponível apenas em
  debug não está acessível. -
  [#4091](https://github.com/flutter/devtools/issues/4091)
* Melhorada a legibilidade do texto colorido com ANSI nas telas de console e de
  logs: cores difíceis de ver no tema claro ou escuro atual, como preto ou
  branco, agora são ajustadas para continuar legíveis. -
  [#10028](https://github.com/flutter/devtools/pull/10028)
* Validadas as requisições recebidas do servidor do DevTools, exigindo os
  métodos `POST` (com `X-DevTools-Request`) ou `OPTIONS` e validando os
  cabeçalhos `Host`, `Origin` e `Sec-Fetch-Site`, para proteger contra
  Cross-Site Request Forgery (CSRF), DNS rebinding e ataques de origem cruzada. -
  [#10082](https://github.com/flutter/devtools/pull/10082)
* Restringidas as URIs de conexão com o serviço da VM aos esquemas permitidos e
  aos hosts de loopback. -
  [#10091](https://github.com/flutter/devtools/pull/10091)
* Validadas as URIs de raiz de package detectadas a partir de conexões com o
  serviço da VM antes de registrá-las como raízes de workspace de IDE no Dart
  Tooling Daemon (DTD). -
  [#10096](https://github.com/flutter/devtools/pull/10096)

## Atualizações de desempenho {:#performance-updates}

* Corrigido o problema em que a aba Frame Analysis exibia "No timeline event
  analysis data available for this frame" quando um frame era selecionado antes
  de seus eventos de timeline terem sido buscados da VM. -
  [#10050](https://github.com/flutter/devtools/pull/10050)
* Corrigido um bug em que os dados exportados da tela Performance podiam estar
  sem os eventos de timeline mais recentes. -
  [#10055](https://github.com/flutter/devtools/pull/10055),
  [#9731](https://github.com/flutter/devtools/issues/9731)

## Atualizações do profiler de rede {:#network-profiler-updates}

* Corrigido um problema em que os controles da barra de ferramentas e a barra de
  status do rodapé da tela Network transbordavam e se sobrepunham em telas
  estreitas. Em larguras compactas, o link do vídeo tutorial e as ações
  embutidas do DevTools foram movidos para o menu More actions no rodapé. -
  [#10004](https://github.com/flutter/devtools/issues/10004)

## Atualizações de logs {:#logging-updates}

* Corrigidas as unidades de tempo e a natureza cumulativa dos eventos de GC. -
  [#9890](https://github.com/flutter/devtools/pull/9890)
* Corrigido um bug em que mensagens de log longas do `dart:developer` perdiam a
  visualização estruturada de Details. -
  [#10011](https://github.com/flutter/devtools/pull/10011)
* Corrigida a renderização de mensagens de log com cores ANSI, que aparecia com
  texto preto e fonte maior, e removidos os códigos de escape ANSI brutos da
  visualização Details. -
  [#10028](https://github.com/flutter/devtools/pull/10028)

## Atualizações da ferramenta de tamanho do app {:#app-size-tool-updates}

* Corrigida a cor do texto da dica de ferramenta (tooltip) do treemap nos temas
  claro e escuro. -
  [#10035](https://github.com/flutter/devtools/pull/10035)

## Atualizações das extensões do DevTools {:#devtools-extension-updates}

* Validado o acesso ao sistema de arquivos pelas extensões do DevTools, rejeitando
  URIs `file://` não locais (como caminhos UNC), caminhos `buildLocation`
  inválidos e links simbólicos quebrados ou fora dos limites, para impedir que
  extensões acessem arquivos arbitrários fora da raiz do package ou do diretório
  de build. -
  [#10083](https://github.com/flutter/devtools/pull/10083)
* Corrigida uma condição de corrida ao executar o DevTools pela CLI ou de forma
  standalone, para que a raiz do package do app conectado seja registrada no Dart
  Tooling Daemon antes de as extensões do DevTools disponíveis serem atualizadas. -
  [#10086](https://github.com/flutter/devtools/pull/10086)
* Restrito o acesso ao arquivo de opções das extensões do DevTools às extensões
  atualmente servidas, rejeitados os arquivos `devtools_options.yaml` que são
  links simbólicos e impedida a criação de diretórios pai ausentes. -
  [#10088](https://github.com/flutter/devtools/pull/10088)
* Validadas as strings de versão das extensões do DevTools e evitadas colisões de
  identificadores de extensão ao servir os assets das extensões. -
  [#10090](https://github.com/flutter/devtools/pull/10090)
* Passou a ser resolvida a raiz do package do app conectado no servidor do
  DevTools, por meio da URI do serviço da VM, ao servir as extensões do DevTools,
  em vez de aceitar uma URI de arquivo de raiz do package enviada pelo cliente. -
  [#10097](https://github.com/flutter/devtools/pull/10097)
* Validados `MessageEvent.origin` e `MessageEvent.source` em eventos `postMessage`
  entre o DevTools e as extensões incorporadas, para rejeitar mensagens de origens
  não confiáveis ou de fontes de janela inesperadas. -
  [#10099](https://github.com/flutter/devtools/pull/10099)

## Histórico completo de commits {:#full-commit-history}

Para encontrar a lista completa de mudanças nesta versão, confira o
[log de git do DevTools](https://github.com/flutter/devtools/tree/v2.63.0).
