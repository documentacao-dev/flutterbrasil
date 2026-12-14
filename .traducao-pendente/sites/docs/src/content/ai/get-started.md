---
ia-translate: true
title: Comece a desenvolver com IA
shortTitle: Comece aqui
description: >-
  Aprenda a configurar e usar plugins de agentes de IA para Flutter e Dart
  com o assistente de código de sua preferência.
---

Assistentes de código com IA podem acelerar seu fluxo de desenvolvimento Flutter
escrevendo código, corrigindo erros e construindo funcionalidades completas.

Por padrão, assistentes de IA de propósito geral podem não ter o contexto mais
recente sobre padrões do Flutter, diagnósticos de projeto ou pacotes de terceiros.
Instalar o plugin oficial de agente do Flutter equipa seu assistente com
ferramentas e receitas dedicadas, feitas sob medida para o desenvolvimento
em Flutter e Dart.

## Como os plugins de IA do Flutter funcionam {:#how-flutter-ai-plugins-work}

Um **plugin de agente** reúne as ferramentas e o conhecimento de que um assistente
de IA precisa para entender e modificar sua base de código Flutter.

Quando você instala um plugin oficial de agente do Flutter, ele conecta seu
assistente a quatro capacidades principais:

* **[Skills de agente](/ai/tools#agent-skills)**: guias procedimentais sob demanda
  dos repositórios oficiais do Flutter e do Dart que ensinam o assistente a
  executar tarefas específicas, como criar layouts responsivos, gerenciar estado
  ou escrever testes de widget.
* **[Regras de agente](/ai/tools#agent-rules)**: instruções persistentes que guiam
  as respostas de um assistente, como acionar proativamente o hot reload com
  estado ao editar widgets Flutter.
* **[Servidor MCP do Dart e Flutter](/ai/tools#dart-and-flutter-mcp-server)**:
  um servidor Model Context Protocol (MCP) que conecta o assistente ao SDK do Dart,
  dando a ele acesso em tempo real a diagnósticos do analyzer, resolução de símbolos,
  executores de testes e inspeção de runtime.
* **[Agentes especializados](/ai/tools#specialized-agents)**: personas de assistente
  focadas, feitas sob medida para fluxos de trabalho dedicados, como o agente de
  acessibilidade do Flutter (`a11y`), que faz auditorias automatizadas de
  acessibilidade e correções de código.

Essas ferramentas funcionam em conjunto automaticamente: o assistente usa as
ferramentas MCP para consultar o estado ao vivo do projeto e a análise estática,
enquanto usa as skills de agente para orientar suas estratégias de codificação e
boas práticas.

Além dos plugins principais do Flutter, você também pode equipar seu assistente com
skills distribuídas diretamente por pacotes de terceiros no `pub.dev`, usando
[skills de pacotes](https://dart.dev/ai/package-skills).

Para saber mais sobre a arquitetura subjacente e as capacidades de cada ferramenta,
confira [Como as ferramentas de IA do Flutter funcionam](/ai/tools).

## Escolha seu agente de codificação com IA {:#choose-your-ai-coding-agent}

Selecione seu agente abaixo para ver instruções sobre como instalar os plugins
oficiais e configurar as ferramentas para o desenvolvimento Flutter.

<Tabs key="ai-agent-tabs" wrapped="true">

<Tab name="Antigravity">

<<<<<<< pt
O [Antigravity](
||||||| base_en
[Antigravity](
=======
[Antigravity](https://antigravity.google/) is an agentic development platform
by Google, available as a desktop app, a CLI (`agy`), and extensions for
VS Code and other editors.

Install the official [Dart and Flutter plugin](
>>>>>>> new_en
https://antigravity.google/docs/build-with-google/#dart-and-flutter)
<<<<<<< pt
é uma plataforma de desenvolvimento agêntico do Google que inclui o Antigravity
IDE, extensões de IDE (para VS Code e outros editores) e o Antigravity CLI.
||||||| base_en
is an agentic development platform by Google that includes the Antigravity
IDE, IDE extensions (for VS Code and other editors), and the Antigravity CLI.
=======
from the [Plugin Marketplace](https://antigravity.google/docs/marketplace).
It bundles Flutter and Dart skills, hot reload rules,
the Flutter Accessibility agent, and the Dart and Flutter MCP server.
Installed plugins sync across the desktop app, CLI, and IDE extensions,
so you only need to install the plugin once.
>>>>>>> new_en

<<<<<<< pt
**Antigravity IDE e extensões**
||||||| base_en
**Antigravity IDE and extensions**
=======
**Antigravity App**
>>>>>>> new_en

<<<<<<< pt
Equipe o Antigravity IDE ou a extensão do Antigravity (como no VS Code)
com as ferramentas oficiais do Dart e do Flutter:
||||||| base_en
Equip the Antigravity IDE or Antigravity extension (such as in VS Code)
with official Dart and Flutter tools:
=======
Add the plugin from the Marketplace:
>>>>>>> new_en

<<<<<<< pt
1. Abra **Settings** no Antigravity clicando no ícone de engrenagem ou pressionando
   <kbd class="special-key">Cmd/Ctrl</kbd> + <kbd>,</kbd>.
1. Clique na aba **Customizations**.
1. Na seção **Build with Google Plugins**, clique em **Customize**.
1. Clique em **Download** ao lado da integração **Dart and Flutter**.
||||||| base_en
1. Open **Settings** in Antigravity by clicking the gear icon or pressing
   <kbd class="special-key">Cmd/Ctrl</kbd> + <kbd>,</kbd>.
1. Click the **Customizations** tab.
1. In the **Build with Google Plugins** section, click **Customize**.
1. Click **Download** next to the **Dart and Flutter** integration.
=======
1. In the left sidebar, click **Plugins**.
1. Search for **Dart and Flutter**.
1. Click **+** next to the plugin (or open the card and click **Add**).
>>>>>>> new_en

<<<<<<< pt
Para verificar a instalação, abra o painel **Agent**
(<kbd class="special-key">Cmd/Ctrl</kbd> + <kbd>L</kbd>) e pergunte ao agente:
||||||| base_en
To verify the installation, open the **Agent** panel
(<kbd class="special-key">Cmd/Ctrl</kbd> + <kbd>L</kbd>) and ask the agent:
=======
To verify the installation, start a new conversation and ask the agent:
>>>>>>> new_en

```text
Summarize the Dart and Flutter tools and skills available in this project.
```

**Antigravity CLI**

<<<<<<< pt
O Antigravity CLI é executado com o comando `agy` no seu terminal.
||||||| base_en
The Antigravity CLI runs as the `agy` command in your terminal.
=======
The Antigravity CLI runs as the `agy` command in your terminal.
If you haven't signed in yet, run `agy` once to authenticate in your browser.
>>>>>>> new_en

<<<<<<< pt
1. Configure o servidor MCP do Dart e Flutter no arquivo `.agents/mcp_config.json`
   do seu projeto (ou globalmente em
   `~/.gemini/config/mcp_config.json`):
||||||| base_en
1. Configure the Dart and Flutter MCP server in your project's
   `.agents/mcp_config.json` file (or globally in
   `~/.gemini/config/mcp_config.json`):
=======
Install and verify the plugin from your terminal:
>>>>>>> new_en

1. Install the Dart and Flutter plugin:

   ```bash
   agy plugin install flutter@antigravity-plugins-official
   ```

<<<<<<< pt
1. Instale as skills oficiais de Flutter e Dart no seu workspace:
||||||| base_en
1. Install official Flutter and Dart skills into your workspace:
=======
1. Check that the plugin is installed and enabled:
>>>>>>> new_en

   ```bash
   agy plugin list
   ```

1. Inicie uma sessão interativa na raiz do seu projeto:

   ```bash
   agy
   ```

**Antigravity extensions**

Antigravity extensions for VS Code, Visual Studio, Eclipse, JetBrains IDEs,
Android Studio, Zed, and Xcode automatically pick up plugins installed
through the Antigravity App or CLI.

In the VS Code, Visual Studio, and Eclipse extensions,
you can also install the plugin from the Antigravity panel:

1. Open the sidebar inside the Antigravity panel and click **Plugins**.
1. Search for **Dart and Flutter**.
1. Click **+** next to the plugin (or open the card and click **Add**).

To verify the installation, start a new conversation and ask the agent:

```text
Summarize the Dart and Flutter tools and skills available in this project.
```

</Tab>

<Tab name="Claude Code">

O [Claude Code](https://code.claude.com/) é um assistente de codificação agêntico
da Anthropic que roda no seu terminal.

**Instale o plugin oficial**

<<<<<<< pt
Equipe o Claude Code com as skills oficiais de Flutter e Dart e a configuração MCP:
||||||| base_en
Equip Claude Code with official Flutter and Dart skills and MCP configuration:
=======
Equip Claude Code with official Flutter and Dart skills and MCP configuration
by installing the
[Dart and Flutter plugin](
https://claude.com/marketplace/plugins/dart-and-flutter)
from the Claude Marketplace:
>>>>>>> new_en

<<<<<<< pt
1. Adicione o marketplace de plugins do Claude Code:
||||||| base_en
1. Add the marketplace for Claude Code plugins:
=======
```bash
claude plugin install dart-and-flutter@anthropic-plugin-directory
```
>>>>>>> new_en

The plugin's source is available in the
[`flutter/agent-plugins`](https://github.com/flutter/agent-plugins) repository.

<<<<<<< pt
1. Instale o plugin de Flutter e Dart:
||||||| base_en
1. Install the Flutter and Dart plugin:
=======
:::note
If you previously installed the plugin from the
`flutter/agent-plugins` marketplace,
remove that version to avoid having two copies of the plugin:
>>>>>>> new_en

```bash
claude plugin uninstall dart-flutter@dart-flutter
claude plugin marketplace remove dart-flutter
```
:::

**Configure as regras do agente**

Os plugins do Claude Code descobrem skills e servidores MCP,
mas não carregam automaticamente as regras dos plugins.
Para equipar o Claude Code com as regras oficiais do Flutter,
adicione as regras que você quiser do
[repositório oficial de regras](https://github.com/flutter/agent-plugins/tree/main/rules)
ao arquivo `CLAUDE.md` do seu projeto.

**Verifique a instalação**

Verifique se o plugin está ativo no Claude Code:

```bash
claude plugin list
```

</Tab>

<Tab name="Cursor">

O [Cursor](https://cursor.com/) é um editor de código com IA construído sobre o VS Code.

**Instale o plugin oficial**

Equipe o Cursor com as skills oficiais de Flutter e Dart e a configuração MCP
usando qualquer um dos seguintes métodos:

* Acesse o [plugin Dart and Flutter](https://cursor.com/marketplace/flutter)
  no Cursor Marketplace e selecione **Add to Cursor**.
* No Cursor, abra **Customize**, depois pesquise e adicione **Dart and Flutter**.
* Em uma sessão de chat do Cursor, execute `/add-plugin dart-flutter`.

O Cursor descobre automaticamente as skills incluídas e configura
o servidor MCP do Dart e Flutter.

**Configure as regras do agente**

O Cursor oferece suporte a regras com escopo por arquivo no diretório `.cursor/rules/`,
usando arquivos `.mdc`.
Para equipar o Cursor com as regras oficiais do Flutter,
baixe os arquivos `.mdc` do
[repositório oficial de regras](https://github.com/flutter/agent-plugins/tree/main/rules)
para o diretório `.cursor/rules/` do seu projeto.

</Tab>

<Tab name="Codex">

O [Codex](https://chatgpt.com/codex) é um assistente de codificação agêntico
projetado para fluxos de trabalho no terminal e na IDE.

**Instale o plugin oficial**

Equipe o Codex com as skills oficiais de Flutter e Dart e a configuração MCP:

1. Adicione o marketplace de plugins do Dart e Flutter para o Codex:

   ```bash
   codex plugin marketplace add flutter/agent-plugins
   ```

1. Instale o plugin do Dart e Flutter:

   ```bash
   codex plugin add dart-flutter@dart-flutter
   ```

**Configure as regras do agente**

Os plugins do Codex instalam skills e servidores MCP,
mas não incluem regras automaticamente.
Para equipar o Codex com as regras oficiais do Flutter,
baixe os arquivos de regra `.md` do
[repositório oficial de regras](https://github.com/flutter/agent-plugins/tree/main/rules)
para o diretório `.agent/rules/` do seu projeto,
ou acrescente as instruções das regras ao `CODEX.md`.

**Verifique a instalação**

Verifique se o plugin está ativo no Codex:

```bash
codex plugin list
```

</Tab>

<Tab name="GitHub Copilot">

O [GitHub Copilot](https://github.com/features/copilot) no VS Code oferece suporte
a codificação agêntica, chamada de ferramentas via MCP e instruções personalizadas
para o workspace.

**Configure o servidor MCP**

1. Verifique se a extensão **Model Context Protocol (MCP)** está habilitada no VS Code.
1. Crie ou abra `.vscode/mcp.json` no seu workspace e adicione o servidor MCP
   do Dart:

   ```json
   {
     "servers": {
       "dart": {
         "command": "dart",
         "args": ["mcp-server"]
       }
     }
   }
   ```

**Instale as skills de agente**

Na raiz do seu projeto Flutter, instale as skills oficiais usando a flag universal:

```bash
# Install Flutter skills
npx skills add flutter/agent-plugins --skill '*' --agent universal --yes

# Install Dart skills
npx skills add dart-lang/skills --skill '*' --agent universal --yes
```

**Configure as regras do agente**

O GitHub Copilot oferece suporte a instruções personalizadas do workspace em
`.github/copilot-instructions.md`.
Para equipar o Copilot com as regras oficiais do Flutter,
adicione as regras que você quiser do
[repositório oficial de regras](https://github.com/flutter/agent-plugins/tree/main/rules)
ao arquivo `.github/copilot-instructions.md` do seu projeto.

</Tab>

<Tab name="Other">

Se você usa outro assistente de codificação (como Windsurf, Zed ou Cline)
que oferece suporte ao Model Context Protocol (MCP) ou à especificação de Agent Skills,
configure as ferramentas manualmente.

**Configure o servidor MCP**

A maioria dos clientes compatíveis com MCP usa um formato de configuração JSON padrão.
Adicione a seguinte entrada ao arquivo de configuração MCP do seu cliente:

```json
{
  "mcpServers": {
    "dart": {
      "command": "dart",
      "args": ["mcp-server"]
    }
  }
}
```

Para guias de configuração específicos de cada cliente, argumentos de linha de comando
e solução de problemas, consulte o
[repositório do servidor MCP do Dart e Flutter](
https://github.com/dart-lang/ai/tree/main/pkgs/dart_mcp_server).

**Instale as skills de agente**

Use a CLI `skills` para baixar as skills para o diretório padrão
`.agents/skills` do seu workspace:

```bash
# Install Flutter skills
npx skills add flutter/agent-plugins --skill '*' --agent universal --yes

# Install Dart skills
npx skills add dart-lang/skills --skill '*' --agent universal --yes
```

**Configure as regras do agente**

Se o seu assistente de código oferece suporte a instruções ou regras de projeto
(como `.windsurfrules` do Windsurf ou `.clinerules` do Cline),
copie ou baixe as regras do
[repositório oficial de regras](https://github.com/flutter/agent-plugins/tree/main/rules)
para o arquivo de configuração do seu assistente.

</Tab>

</Tabs>

## Próximos passos {:#next-steps}

* Para saber mais sobre como skills e ferramentas interagem, confira
  [Como as ferramentas de IA do Flutter funcionam](/ai/tools).
* Para descobrir e instalar skills de dependências, consulte
  [Skills de pacotes](https://dart.dev/ai/package-skills).
* Para publicar skills com seus próprios pacotes, consulte
  [Distribua skills com pacotes](https://dart.dev/tools/pub/package-skills).
* Para dar ao seu assistente acesso de busca à documentação oficial de Flutter e Dart,
  conecte-se ao [servidor MCP Developer Knowledge](
  https://developers.google.com/knowledge/mcp).
<<<<<<< pt
* Para explorar os plugins oficiais, confira o repositório
  [flutter/agent-plugins](https://github.com/flutter/agent-plugins).
||||||| base_en
* To explore the official plugins, check out the
  [flutter/agent-plugins](https://github.com/flutter/agent-plugins) repository.
=======
* To explore the official plugins, check out the
  [flutter/agent-plugins](https://github.com/flutter/agent-plugins) repository.
* To equip your agent for Firebase services such as Cloud Firestore,
  Authentication, and Firebase AI Logic, install skills from the
  [firebase/agent-skills](https://github.com/firebase/agent-skills)
  repository alongside the Flutter and Dart skills. To learn more, check out
  [Firebase agent skills](https://firebase.google.com/docs/ai-assistance/agent-skills).
>>>>>>> new_en
