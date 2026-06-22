#!/usr/bin/env bash

# ============================================================
#  GIT MENU - Ferramenta de inicialização e configuração Git
# ============================================================

PASTA_ATUAL="$(pwd)"
PASTA_DEFINIDA=""

# Cores
R='\033[0;31m'  # vermelho
G='\033[0;32m'  # verde
Y='\033[1;33m'  # amarelo
B='\033[0;34m'  # azul
C='\033[0;36m'  # ciano
W='\033[1;37m'  # branco
NC='\033[0m'    # reset

ok()   { echo -e "  ${G}[OK]${NC} $*"; }
err()  { echo -e "  ${R}[ERRO]${NC} $*"; }
info() { echo -e "  ${C}[INFO]${NC} $*"; }
warn() { echo -e "  ${Y}[AVISO]${NC} $*"; }

pausar() { echo; read -rp "  Pressione Enter para continuar..." _; }

# ============================================================
# MENU PRINCIPAL
# ============================================================
menu_principal() {
    while true; do
        clear
        echo
        echo -e "  ${W}╔══════════════════════════════════════════════╗${NC}"
        echo -e "  ${W}║           GIT MENU - Configuração           ║${NC}"
        echo -e "  ${W}╚══════════════════════════════════════════════╝${NC}"
        echo
        if [ -n "$PASTA_DEFINIDA" ]; then
            echo -e "  Pasta selecionada: ${G}$PASTA_DEFINIDA${NC}"
        else
            echo -e "  Pasta selecionada: ${Y}[Nenhuma - use opção 1 ou 2]${NC}"
        fi
        echo
        echo -e "  ${B}── Configurar Pasta ──────────────────────────${NC}"
        echo "   1. Definir pasta manualmente"
        echo "   2. Usar pasta atual  [$PASTA_ATUAL]"
        echo
        echo -e "  ${B}── Operações Git ─────────────────────────────${NC}"
        echo "   3. git init"
        echo "   4. git remote add origin"
        echo "   5. git checkout (branch)"
        echo "   6. git pull"
        echo
        echo "   7. Executar tudo em sequência"
        echo "   0. Sair"
        echo
        read -rp "  Escolha uma opção: " OPCAO

        case "$OPCAO" in
            1) definir_pasta ;;
            2) usar_pasta_atual ;;
            3) git_init ;;
            4) git_remote ;;
            5) git_checkout ;;
            6) git_pull ;;
            7) sequencia_completa ;;
            0) sair ;;
            *) err "Opção inválida."; pausar ;;
        esac
    done
}

# ============================================================
# VERIFICAR SE PASTA ESTÁ DEFINIDA
# ============================================================
verificar_pasta() {
    if [ -z "$PASTA_DEFINIDA" ]; then
        err "Nenhuma pasta definida."
        info "Use a opção 1 ou 2 primeiro."
        pausar
        return 1
    fi
    return 0
}

# ============================================================
# 1. DEFINIR PASTA MANUALMENTE
# ============================================================
definir_pasta() {
    clear
    echo
    echo -e "  ${B}── Definir Pasta ─────────────────────────────${NC}"
    echo
    echo "  Pasta atual: $PASTA_ATUAL"
    echo
    read -rp "  Digite o caminho da pasta (ou Enter para cancelar): " NOVA_PASTA

    if [ -z "$NOVA_PASTA" ]; then
        info "Cancelado."
        pausar
        return
    fi

    if [ ! -d "$NOVA_PASTA" ]; then
        echo
        warn "Pasta não encontrada. Deseja criá-la?"
        read -rp "  (S/N): " CRIAR
        if [[ "${CRIAR,,}" == "s" ]]; then
            if mkdir -p "$NOVA_PASTA" 2>/dev/null; then
                ok "Pasta criada com sucesso."
            else
                err "Não foi possível criar a pasta."
                pausar
                return
            fi
        else
            return
        fi
    fi

    PASTA_DEFINIDA="$NOVA_PASTA"
    ok "Pasta definida: $PASTA_DEFINIDA"
    pausar
}

# ============================================================
# 2. USAR PASTA ATUAL
# ============================================================
usar_pasta_atual() {
    PASTA_DEFINIDA="$PASTA_ATUAL"
    echo
    ok "Pasta definida para a pasta atual:"
    echo "       $PASTA_DEFINIDA"
    pausar
}

# ============================================================
# 3. GIT INIT
# ============================================================
git_init() {
    verificar_pasta || return
    clear
    echo
    echo -e "  ${B}── git init ──────────────────────────────────${NC}"
    echo "  Pasta: $PASTA_DEFINIDA"
    echo

    cd "$PASTA_DEFINIDA" || { err "Não foi possível acessar a pasta."; pausar; return; }

    if git init; then
        echo; ok "Repositório inicializado com sucesso."
    else
        echo; err "Falha ao executar git init."
    fi
    pausar
}

# ============================================================
# 4. GIT REMOTE ADD ORIGIN
# ============================================================
git_remote() {
    verificar_pasta || return
    clear
    echo
    echo -e "  ${B}── git remote add origin ─────────────────────${NC}"
    echo "  Pasta: $PASTA_DEFINIDA"
    echo
    read -rp "  URL do repositório remoto: " REMOTE_URL

    if [ -z "$REMOTE_URL" ]; then
        err "URL não informada."
        pausar
        return
    fi

    cd "$PASTA_DEFINIDA" || { err "Não foi possível acessar a pasta."; pausar; return; }

    if git remote get-url origin &>/dev/null; then
        echo
        warn "Remote 'origin' já existe:"
        git remote get-url origin
        echo
        read -rp "  Deseja substituir? (S/N): " SOBRESCREVER
        if [[ "${SOBRESCREVER,,}" == "s" ]]; then
            git remote set-url origin "$REMOTE_URL"
            ok "Remote atualizado."
        else
            info "Operação cancelada."
        fi
    else
        if git remote add origin "$REMOTE_URL"; then
            ok "Remote adicionado: $REMOTE_URL"
        else
            err "Falha ao adicionar remote."
        fi
    fi
    pausar
}

# ============================================================
# 5. GIT CHECKOUT
# ============================================================
git_checkout() {
    verificar_pasta || return
    clear
    echo
    echo -e "  ${B}── git checkout ──────────────────────────────${NC}"
    echo "  Pasta: $PASTA_DEFINIDA"
    echo

    cd "$PASTA_DEFINIDA" || { err "Não foi possível acessar a pasta."; pausar; return; }

    echo "  Branches disponíveis:"
    git branch -a 2>/dev/null || info "Nenhuma branch ainda (repositório vazio)."
    echo
    read -rp "  Nome da branch (Enter para 'main'): " BRANCH
    [ -z "$BRANCH" ] && BRANCH="main"

    echo
    echo "  Criando/alternando para a branch '$BRANCH'..."
    if git checkout -b "$BRANCH" 2>/dev/null; then
        ok "Branch '$BRANCH' criada e ativada."
    elif git checkout "$BRANCH"; then
        ok "Branch '$BRANCH' ativada."
    else
        err "Falha ao executar checkout."
    fi
    pausar
}

# ============================================================
# 6. GIT PULL
# ============================================================
git_pull() {
    verificar_pasta || return
    clear
    echo
    echo -e "  ${B}── git pull ──────────────────────────────────${NC}"
    echo "  Pasta: $PASTA_DEFINIDA"
    echo

    cd "$PASTA_DEFINIDA" || { err "Não foi possível acessar a pasta."; pausar; return; }

    REMOTE_PULL="origin"

    read -rp "  Branch (Enter para 'main'): " BRANCH_PULL
    [ -z "$BRANCH_PULL" ] && BRANCH_PULL="main"

    echo
    echo "  Executando: git pull $REMOTE_PULL $BRANCH_PULL"
    echo

    if git pull "$REMOTE_PULL" "$BRANCH_PULL"; then
        echo; ok "Pull concluído com sucesso."
    else
        echo; err "Falha ao executar git pull."
    fi
    pausar
}

# ============================================================
# 7. SEQUÊNCIA COMPLETA
# ============================================================
sequencia_completa() {
    verificar_pasta || return
    clear
    echo
    echo -e "  ${B}── Sequência Completa ────────────────────────${NC}"
    echo "  Pasta: $PASTA_DEFINIDA"
    echo
    echo "  Serão executados em ordem:"
    echo "    1) git init"
    echo "    2) git remote add origin"
    echo "    3) git checkout -b <branch>"
    echo "    4) git pull origin <branch>"
    echo
    read -rp "  Continuar? (S/N): " CONFIRMAR
    [[ "${CONFIRMAR,,}" != "s" ]] && return

    echo
    read -rp "  URL do remote: " SEQ_URL
    if [ -z "$SEQ_URL" ]; then
        err "URL obrigatória para a sequência completa."
        pausar
        return
    fi

    read -rp "  Branch (Enter para 'main'): " SEQ_BRANCH
    [ -z "$SEQ_BRANCH" ] && SEQ_BRANCH="main"

    cd "$PASTA_DEFINIDA" || { err "Não foi possível acessar a pasta."; pausar; return; }

    echo

    # 1 - git init
    echo -e "  ${C}[1/4]${NC} git init..."
    if ! git init; then
        err "git init falhou."; pausar; return
    fi
    echo

    # 2 - git remote
    echo -e "  ${C}[2/4]${NC} git remote add origin $SEQ_URL..."
    if git remote get-url origin &>/dev/null; then
        git remote set-url origin "$SEQ_URL"
    else
        git remote add origin "$SEQ_URL"
    fi
    echo

    # 3 - git checkout
    echo -e "  ${C}[3/4]${NC} git checkout -b $SEQ_BRANCH..."
    git checkout -b "$SEQ_BRANCH" 2>/dev/null || git checkout "$SEQ_BRANCH"
    echo

    # 4 - git pull
    echo -e "  ${C}[4/4]${NC} git pull origin $SEQ_BRANCH..."
    if ! git pull origin "$SEQ_BRANCH"; then
        warn "Pull pode não ter funcionado (remote vazio?)."
    fi

    echo
    echo -e "  ${B}── Concluído ─────────────────────────────────${NC}"
    pausar
}

# ============================================================
# SAIR
# ============================================================
sair() {
    clear
    echo
    echo "  Até mais!"
    echo
    exit 0
}

# ============================================================
# ENTRADA
# ============================================================
menu_principal
