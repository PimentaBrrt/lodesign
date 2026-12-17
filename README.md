# LoDesign

Um app de diagramação: páginas, molduras de texto e imagem, estilos de parágrafo e caractere,
páginas-mestre, grades e guias, exportação em PDF, e arquivos IDML (e INDD) do InDesign.

LoDesign é o [DesignCraft](https://github.com/storytold/designcraft) (editor de diagramação de
código aberto em Rust, MIT OR Apache-2.0) com outro nome, outro ícone e sem os links e o
atualizador do ArtCraft. Este repositório não guarda uma cópia do DesignCraft: guarda só as
mudanças, e toda semana o GitHub Actions aplica essas mudanças no DesignCraft mais novo, compila e
publica um Release. Assim as novidades do DesignCraft chegam sozinhas. É irmão do
[Loloshop](https://github.com/PimentaBrrt/loloshop) e do
[Illostrator](https://github.com/PimentaBrrt/Illostrator), feito do mesmo jeito.

## Instalar

Baixe e abra o **[Lolobe Installer](https://github.com/PimentaBrrt/loloshop/releases/download/instalador/Lolobe-Installer.exe)**, que instala o Pacote Lolobe: o Loloshop, o Illostrator e o LoDesign. Ele deixa escolher os apps,
baixa a versão mais nova de cada um, cria os atalhos, liga a atualização automática e conecta ao
Claude Desktop. Para remover: **Configurações › Apps › Apps instalados › Pacote Lolobe**.

O instalador não tem assinatura digital, então o Windows pode desconfiar dele:

- **"O Windows protegeu o computador"** (SmartScreen): clique em **Mais informações** e depois em
  **Executar assim mesmo**.
- **"Uma política de Controle de Aplicativo bloqueou este arquivo"** (Controle Inteligente de
  Aplicativos): o Windows consulta a reputação do arquivo na Microsoft, e às vezes a segunda
  tentativa já abre. Se continuar bloqueando, use o comando abaixo.

Ou, sem o instalador, no PowerShell:

```powershell
irm https://raw.githubusercontent.com/PimentaBrrt/lodesign/main/install/instalar.ps1 | iex
```

Isso coloca o LoDesign no Menu Iniciar e na Área de Trabalho e liga a atualização automática
(ao entrar no Windows e todo dia ao meio-dia). Com o app aberto, a versão nova espera ele fechar.
O log fica em `%LOCALAPPDATA%\Programs\LoDesign\atualizar.log`. Rodar o comando de novo é
seguro: atualiza tudo sem duplicar nada. Para remover:
`%LOCALAPPDATA%\Programs\LoDesign\desinstalar.ps1`.

### No Claude Desktop

O instalador também registra o servidor MCP `lodesign` no Claude Desktop (o `lodesign-cli.exe`,
instalado junto com o app). Depois de fechar e abrir o Claude, dá para pedir coisas como "monta um
cartaz A4 com um título grande e uma foto no LoDesign e exporta em PDF". O Claude lê a pasta
Imagens e só grava em `Imagens\LoDesign Claude`; ele não precisa do LoDesign aberto.

## Como funciona

| Arquivo | O que faz |
|---|---|
| `layer/rename.sh` | Troca "DesignCraft" por "LoDesign" nos fontes Rust e nas traduções (com algumas exceções, explicadas no script) |
| `layer/lodesign.patch` | As mudanças de código feitas à mão: menu Ajuda, links do ArtCraft, Discord, atualizador desligado, metadados do `.exe` |
| `layer/BASE` | O commit do DesignCraft em que o patch foi feito |
| `layer/overlay/` | Arquivos que substituem os do DesignCraft (o ícone) |
| `layer/i18n.sh` | Baixa as traduções (craft-i18n), com o mesmo rename e as frases em português que o patch acrescenta |
| `layer/update-guard.sh` | Falha a build se o app puder procurar atualização nos Releases do DesignCraft |
| `layer/build-tree.sh` | Monta a árvore do LoDesign a partir de um commit do DesignCraft |
| `layer/make-patch.sh` | Salva mudanças de código como o novo `lodesign.patch` |
| `.github/workflows/release.yml` | Todo domingo: monta, testa, compila e publica o Release |
| `install/` | Instalação, atualização automática e registro no Claude Desktop, no Windows |

O workflow só publica quando o DesignCraft, a camada ou o próprio workflow mudaram, e só se a
compilação e os testes passarem. Se algo falhar, a última versão continua sendo a que ela recebe,
e o GitHub manda um e-mail avisando da falha.

## Compilar no Windows

Precisa do Rust e do Visual Studio Build Tools (C++). No Git Bash, monte a árvore; no PowerShell,
compile (no Git Bash, o `link` do coreutils atrapalha o linker do MSVC):

```bash
layer/build-tree.sh upstream main
```

```powershell
cd upstream; cargo run --release -p designcraft
```

## Quando o patch para de aplicar

Se o DesignCraft mudar um dos arquivos que o patch altera, o workflow falha com
`conflict: <arquivo>`. Para consertar:

```bash
layer/build-tree.sh upstream main          # falha e mostra os arquivos em conflito
cd upstream
git cherry-pick refs/lodesign/layer
# resolva os conflitos nos arquivos, depois:
git add -A && git -c user.name=x -c user.email=x@x cherry-pick --continue
cd .. && layer/make-patch.sh upstream      # grava o novo patch e o novo BASE
git add layer && git commit -m "Atualiza o patch" && git push
```

O push dispara uma build nova.

## Licença

O código do DesignCraft é MIT OR Apache-2.0 (veja o `NOTICE` e as licenças na árvore montada).
As mudanças e o ícone deste repositório seguem a mesma licença dupla.
