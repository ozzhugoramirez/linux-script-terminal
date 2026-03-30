#!/bin/bash

# ==============================================================================
# SCRIPT DE CONFIGURACIÓN DE ENTORNO AUTOMATIZADO (Zsh + Tmux)
# ==============================================================================

echo "🚀 Iniciando la instalación y configuración del entorno..."

# 1. Verificar que NO se esté ejecutando como root
if [ "$EUID" -eq 0 ]; then
  echo "⚠️  Error: Ejecutá este script con tu usuario normal, NO uses 'sudo ./setup-entorno.sh'."
  echo "El script te va a pedir la contraseña de administrador por su cuenta cuando lo necesite."
  exit 1
fi

# 2. Actualizar e instalar dependencias
echo "📦 Actualizando repositorios e instalando Zsh, Tmux y Plugins..."
if ! sudo apt-get update -y; then
    echo "❌ Error al actualizar los repositorios. Revisá tu conexión a internet."
    exit 1
fi

if ! sudo apt-get install -y tmux zsh zsh-autosuggestions; then
    echo "❌ Error al instalar los paquetes. Cancelando configuración."
    exit 1
fi

# 3. Configurar Tmux
echo "⚙️  Configurando Tmux..."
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
echo "✅ Tmux configurado con éxito."

# 4. Configurar Zsh
echo "⚙️  Configurando Zsh (Minimalista + Venv + Git + Autosugerencias)..."
# Usamos 'EOF' entre comillas para que Bash no intente leer las variables de Zsh ahora mismo
cat << 'EOF' > ~/.zshrc
# ==========================================
# 1. HISTORIAL (Para que recuerde al cerrar)
# ==========================================
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# ==========================================
# 2. DISEÑO MINIMALISTA, COLORES, TIEMPO, VENV Y GIT
# ==========================================
zmodload zsh/datetime
autoload -Uz vcs_info
setopt prompt_subst

# Ocultar el símbolo % de línea incompleta al inicio (útil para Kali/Debian)
PROMPT_EOL_MARK=""

# Configurar formato de Git: pinta la rama de color magenta, ej: (main)
zstyle ':vcs_info:git:*' formats ' %F{magenta}(%b)%f'

preexec() {
  timer=$EPOCHREALTIME
}

precmd() {
  # 1. Calcular el tiempo con precisión
  if [[ -n $timer ]]; then
    typeset -F SECONDS_ELAPSED=$(( EPOCHREALTIME - timer ))
    typeset -i ROUNDED=$(( SECONDS_ELAPSED + 0.5 ))
    CMD_TIME="${ROUNDED}s"
    unset timer
  else
    CMD_TIME="0s"
  fi

  # 2. Detectar Entorno Virtual (Python venv)
  local VENV_INDICATOR=""
  if [[ -n "$VIRTUAL_ENV" ]]; then
    VENV_INDICATOR="%F{blue}($(basename "$VIRTUAL_ENV"))%f "
  fi

  # 3. Detectar Git
  vcs_info
  local GIT_INDICATOR="${vcs_info_msg_0_}"

  # 4. Armar el diseño final
  if [[ "$PWD" == "$HOME" ]]; then
    PROMPT="%F{yellow}${CMD_TIME}%f ${VENV_INDICATOR}%F{cyan}~%f${GIT_INDICATOR} "
  else
    PROMPT="%F{yellow}${CMD_TIME}%f ${VENV_INDICATOR}%F{cyan}%~%f${GIT_INDICATOR} %F{green}>%f "
  fi
}

# ==========================================
# 3. PLUGINS (Autosugerencias en gris con manejo de errores)
# ==========================================
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
else
    echo "⚠️  Aviso: zsh-autosuggestions no está instalado en la ruta habitual."
fi

# ==========================================
# 4. ALIAS Y COLORES (Archivos, carpetas, etc.)
# ==========================================
alias ls='ls --color=auto'
alias ll='ls -l --color=auto'
alias la='ls -la --color=auto'
alias grep='grep --color=auto'
EOF
echo "✅ Zsh configurado con éxito."

# 5. Cambiar la shell por defecto
echo "🔄 Verificando tu shell predeterminada..."
CURRENT_SHELL=$(basename "$SHELL")

if [ "$CURRENT_SHELL" != "zsh" ]; then
    echo "Cambiando a Zsh..."
    if sudo chsh -s $(which zsh) $USER; then
        echo "✅ Shell cambiada con éxito."
    else
        echo "⚠️  Hubo un problema al cambiar la shell. Ejecutá a mano: chsh -s \$(which zsh)"
    fi
else
    echo "✅ Zsh ya es tu shell predeterminada."
fi

echo "🎉 ¡Todo listo, Seba! Cerrá esta terminal y abrí una nueva para empezar a usar tu entorno impecable."
