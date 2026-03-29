#!/bin/bash

# ==============================================================================
# SCRIPT DE CONFIGURACIÓN DE ENTORNO (Zsh + Tmux)
# ==============================================================================

echo " Iniciando la instalación y configuración del entorno..."

# 1. Verificar que NO se esté ejecutando como root
if [ "$EUID" -eq 0 ]; then
  echo "  Error: Ejecutá este script con tu usuario normal, NO uses 'sudo ./setup-entorno.sh'."
  echo "El script te va a pedir la contraseña de administrador por su cuenta cuando lo necesite."
  exit 1
fi

# 2. Actualizar e instalar dependencias
echo " Actualizando repositorios e instalando Zsh, Tmux y Plugins..."
if ! sudo apt-get update -y; then
    echo " Error al actualizar los repositorios. Revisá tu conexión a internet."
    exit 1
fi

if ! sudo apt-get install -y tmux zsh zsh-autosuggestions; then
    echo " Error al instalar los paquetes. Cancelando configuración."
    exit 1
fi

# 3. Configurar Tmux
echo "  Configurando Tmux (Atajos con Alt)..."
cat << 'EOF' > ~/.tmux.conf
# División de paneles
bind -n M-h split-window -v
bind -n M-v split-window -h

# Navegación rápida
bind -n M-Left select-pane -L
bind -n M-Right select-pane -R
bind -n M-Up select-pane -U
bind -n M-Down select-pane -D

# Soporte para mouse
set -g mouse on
EOF
echo " Tmux configurado."

# 4. Configurar Zsh
echo "  Configurando Zsh (Minimalista + Tiempo + Fix para Kali)..."
cat << 'EOF' > ~/.zshrc
# ==========================================
# 1. HISTORIAL
# ==========================================
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# ==========================================
# 2. DISEÑO MINIMALISTA Y TIEMPO EXACTO
# ==========================================
zmodload zsh/datetime
setopt prompt_subst

preexec() {
  timer=$EPOCHREALTIME
}

precmd() {
  if [[ -n $timer ]]; then
    typeset -F SECONDS_ELAPSED=$(( EPOCHREALTIME - timer ))
    typeset -i ROUNDED=$(( SECONDS_ELAPSED + 0.5 ))
    CMD_TIME="${ROUNDED}s"
    unset timer
  else
    CMD_TIME="0s"
  fi

  if [[ "$PWD" == "$HOME" ]]; then
    DIR_FORMAT="%F{cyan}~%f"
  else
    DIR_FORMAT="%F{cyan}%~%f %F{green}>%f"
  fi

  PROMPT="%F{yellow}${CMD_TIME}%f ${DIR_FORMAT} "
}

# Fix para Kali Linux: Ocultar el símbolo % de línea incompleta
PROMPT_EOL_MARK=""

# ==========================================
# 3. PLUGINS (Con manejo de errores)
# ==========================================
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
else
    echo "⚠️  Aviso: zsh-autosuggestions no está instalado en la ruta habitual."
fi

# ==========================================
# 4. ALIAS Y COLORES
# ==========================================
alias ls='ls --color=auto'
alias ll='ls -l --color=auto'
alias la='ls -la --color=auto'
alias grep='grep --color=auto'
EOF
echo " Zsh configurado."

# 5. Cambiar la shell por defecto
echo " Verificando tu shell predeterminada..."
CURRENT_SHELL=$(basename "$SHELL")

if [ "$CURRENT_SHELL" != "zsh" ]; then
    echo "Cambiando a Zsh..."
    if sudo chsh -s $(which zsh) $USER; then
        echo " Shell cambiada con éxito."
    else
        echo "  Hubo un problema al cambiar la shell. Ejecutá a mano: chsh -s \$(which zsh)"
    fi
else
    echo " Zsh ya es tu shell predeterminada."
fi

echo " ¡Todo listo! Cerrá esta terminal y abrí una nueva para disfrutar tu entorno."
