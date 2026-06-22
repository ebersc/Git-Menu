# 🛠️ Git Menu

Script interativo com menu para configurar repositórios Git rapidamente, disponível para **Windows** (`.bat`) e **Linux/macOS** (`.sh`).

Ideal para quem precisa repetir o fluxo de `init → remote → checkout → pull` com frequência, sem precisar digitar cada comando manualmente.

---

## 📋 Funcionalidades

| Opção | Comando | Descrição |
|-------|---------|-----------|
| 1 | — | Definir pasta manualmente |
| 2 | — | Usar a pasta atual como destino |
| 3 | `git init` | Inicializa um repositório local |
| 4 | `git remote add origin` | Adiciona ou atualiza o remote |
| 5 | `git checkout` | Cria ou alterna para uma branch |
| 6 | `git pull` | Baixa as atualizações do remote |
| 7 | Tudo | Executa as 4 operações em sequência |

---

## 🚀 Como usar

### Windows — `git_menu.bat`

1. Faça o download do arquivo `git_menu.bat`
2. Dê dois cliques para abrir, **ou** execute via Prompt de Comando:

```cmd
git_menu.bat
```

> **Requisito:** [Git for Windows](https://git-scm.com/download/win) instalado e no PATH.

---

### Linux / macOS — `git_menu.sh`

1. Faça o download do arquivo `git_menu.sh`
2. Dê permissão de execução:

```bash
chmod +x git_menu.sh
```

3. Execute:

```bash
./git_menu.sh
```

> **Requisito:** Git instalado (`git --version` para verificar).  
> No Ubuntu/Debian: `sudo apt install git`  
> No macOS: `xcode-select --install`

---

## 🗂️ Fluxo recomendado

```
Abrir o script
     │
     ├─ Opção 1 → Digitar o caminho da pasta
     │    ou
     └─ Opção 2 → Usar a pasta onde o script está rodando
          │
          ▼
     Opção 7 → Sequência completa
          │
          ├─ Informa a URL do repositório remoto
          ├─ Informa o nome da branch (padrão: main)
          │
          └─ Executa automaticamente:
               git init
               git remote add origin <url>
               git checkout -b <branch>
               git pull origin <branch>
```

Ou execute cada operação individualmente pelas opções 3 a 6.

---

## ⚙️ Detalhes de cada operação

### Definir pasta (opções 1 e 2)

Todas as operações Git são executadas **dentro da pasta definida**. Você deve escolher a pasta antes de qualquer outra ação.

- **Opção 1** — digita o caminho completo (ex: `C:\projetos\meu-repo` ou `/home/user/projetos/meu-repo`). Se a pasta não existir, o script oferece criá-la.
- **Opção 2** — usa o diretório de onde o script foi executado.

---

### git init (opção 3)

Inicializa um repositório Git na pasta definida. Equivale a:

```bash
git init
```

---

### git remote add origin (opção 4)

Solicita a URL do repositório remoto. Se já existir um remote chamado `origin`, o script detecta e pergunta se deseja substituir. Equivale a:

```bash
git remote add origin <url>
# ou, se já existir:
git remote set-url origin <url>
```

---

### git checkout (opção 5)

Lista as branches existentes e permite criar uma nova ou alternar para uma já existente. O padrão sugerido é `main`. Equivale a:

```bash
git checkout -b <branch>   # cria e ativa
# ou
git checkout <branch>      # apenas ativa
```

---

### git pull (opção 6)

Solicita o nome do remote (padrão: `origin`) e da branch (padrão: `main`). Equivale a:

```bash
git pull origin main
```

---

### Sequência completa (opção 7)

Executa os 4 passos acima em ordem, pedindo apenas a URL e o nome da branch. Útil para configurar um repositório do zero com poucos prompts.

---

## 📁 Estrutura dos arquivos

```
.
├── git_menu.bat   # Versão Windows (Prompt de Comando)
├── git_menu.sh    # Versão Linux/macOS (Bash)
└── README.md
```

---

## 🔧 Requisitos

| Sistema | Requisito |
|---------|-----------|
| Windows | Git for Windows + CMD ou PowerShell |
| Linux | Git (`apt`, `dnf`, `pacman` etc.) + Bash |
| macOS | Git (via Xcode Tools ou Homebrew) + Bash/Zsh |

---

## 📝 Licença

Uso livre. Sinta-se à vontade para modificar e distribuir.
