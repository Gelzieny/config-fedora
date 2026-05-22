#!/bin/bash

echo "🚀 Atualizando sistema..."
sudo dnf update -y


echo "📦 Instalando básicos..."
sudo dnf install -y git curl wget vim unzip zsh util-linux-user dnf-plugins-core flatpak

# -----------------------------
# 🐍 PYENV
# -----------------------------
echo "🐍 Instalando dependências do pyenv..."

sudo dnf groupinstall -y "Development Tools"

sudo dnf install -y \
gcc zlib-devel bzip2 bzip2-devel readline-devel \
sqlite sqlite-devel openssl-devel tk-devel \
libffi-devel xz-devel make patch

echo "⬇️ Instalando pyenv..."

if [ ! -d "$HOME/.pyenv" ]; then
  curl https://pyenv.run | bash
fi

echo "⚙️ Configurando pyenv no bash..."

grep -q 'PYENV_ROOT' ~/.bashrc || cat <<'EOL' >> ~/.bashrc

# PYENV
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"
eval "$(pyenv virtualenv-init -)"
EOL

# carregar pyenv na sessão atual
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

eval "$(pyenv init - bash)"

echo "🐍 Instalando Python 3.12..."

pyenv install -s 3.12.10

echo "⭐ Definindo Python global..."

pyenv global 3.12.10

echo "🧪 Testando Python..."
python --version

# -----------------------------
# 🐳 DOCKER
# -----------------------------
echo "🧹 Removendo versões antigas do Docker..."
sudo dnf remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine || true

echo "➕ Adicionando repositório oficial do Docker..."
sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo

echo "🐳 Instalando Docker..."
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "🚀 Iniciando Docker..."
sudo systemctl enable --now docker

echo "👤 Adicionando usuário ao grupo docker..."
sudo usermod -aG docker $USER


# -----------------------------
# 🧑‍💻 GIT
# -----------------------------
echo "⚙️ Configurando Git..."
git config --global user.name "Gelzieny R. Martins"
git config --global user.email "gelzieny.martins@goias.gov.br"
git config --global credential.helper store

# -----------------------------
# 📦 FLATPAK + APPS
# -----------------------------
echo "📦 Configurando Flatpak..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "📦 Instalando apps..."
flatpak install -y flathub com.visualstudio.code io.dbeaver.DBeaverCommunity

# 🔧 CONFIGURAÇÃO DO VSCODE (CORREÇÃO DO ERRO /app)
echo "🔧 Configurando VS Code (Flatpak)..."

# Permissões essenciais
flatpak override --user --filesystem=home com.visualstudio.code
flatpak override --user --filesystem=host com.visualstudio.code
flatpak override --user --device=all com.visualstudio.code

# Limpar estado antigo que causa erro de path
rm -rf ~/.var/app/com.visualstudio.code/config/Code

# Criar alias permanente
echo "alias code='flatpak run com.visualstudio.code'" >> ~/.bashrc

# -----------------------------
# 📁 FILEZILLA
# -----------------------------
echo "📁 Instalando FileZilla..."
sudo dnf install -y filezilla


# -----------------------------
# 🔐 SSH
# -----------------------------
echo "🔐 Gerando chaves SSH..."

mkdir -p ~/.ssh
chmod 700 ~/.ssh

# 🔑 Chave GitHub (padrão)
if [ ! -f ~/.ssh/id_ed25519 ]; then
  echo "➡️ Criando chave GitHub..."
  ssh-keygen -t ed25519 -C "gelzieny@gmail.com" -f ~/.ssh/id_ed25519 -N ""
fi

# 🔑 Chave GitLab Goiás
if [ ! -f ~/.ssh/id_ed25519_goias ]; then
  echo "➡️ Criando chave GitLab Goiás..."
  ssh-keygen -t ed25519 -C "gelzieny.martins@goias.gov.br" -f ~/.ssh/id_ed25519_goias -N ""
fi

# 🚀 Iniciar agente SSH
eval "$(ssh-agent -s)"

# 🔑 Adicionar chaves
ssh-add ~/.ssh/id_ed25519
ssh-add ~/.ssh/id_ed25519_goias

# ⚙️ Configurar ~/.ssh/config automaticamente
echo "⚙️ Configurando SSH config..."

cat <<EOL >> ~/.ssh/config

# GitHub
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519

# GitLab Goiás
Host gitlab-goias
  HostName codigo.dev.tools.go.gov.br
  User git
  IdentityFile ~/.ssh/id_ed25519_goias

EOL

chmod 600 ~/.ssh/config

# 📋 Mostrar chaves
echo ""
echo "📋 Chave pública GitHub:"
cat ~/.ssh/id_ed25519.pub

echo ""
echo "📋 Chave pública GitLab Goiás:"
cat ~/.ssh/id_ed25519_goias.pub

# -----------------------------
# 🔐 SSH
# -----------------------------
echo "🔐 Gerando chaves SSH..."

mkdir -p ~/.ssh
chmod 700 ~/.ssh

# 🔑 Chave GitHub (padrão)
if [ ! -f ~/.ssh/id_ed25519 ]; then
  echo "➡️ Criando chave GitHub..."
  ssh-keygen -t ed25519 -C "gelzieny@gmail.com" -f ~/.ssh/id_ed25519 -N ""
fi

# 🔑 Chave GitLab Goiás
if [ ! -f ~/.ssh/id_ed25519_goias ]; then
  echo "➡️ Criando chave GitLab Goiás..."
  ssh-keygen -t ed25519 -C "gelzieny.martins@goias.gov.br" -f ~/.ssh/id_ed25519_goias -N ""
fi

# 🚀 Iniciar agente SSH
eval "$(ssh-agent -s)"

# 🔑 Adicionar chaves
ssh-add ~/.ssh/id_ed25519
ssh-add ~/.ssh/id_ed25519_goias

# ⚙️ Configurar ~/.ssh/config automaticamente
echo "⚙️ Configurando SSH config..."

cat <<EOL >> ~/.ssh/config

# GitHub
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519

# GitLab Goiás
Host gitlab-goias
  HostName codigo.dev.tools.go.gov.br
  User git
  IdentityFile ~/.ssh/id_ed25519_goias

EOL

chmod 600 ~/.ssh/config

# 📋 Mostrar chaves
echo ""
echo "📋 Chave pública GitHub:"
cat ~/.ssh/id_ed25519.pub

echo ""
echo "📋 Chave pública GitLab Goiás:"
cat ~/.ssh/id_ed25519_goias.pub

# -----------------------------
# ⚡ NODE + NVM + ANGULAR
# -----------------------------
echo "⚡ Instalando NVM..."

if [ ! -d "$HOME/.nvm" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

# carregar nvm na sessão atual
export NVM_DIR="$HOME/.nvm"
source "$NVM_DIR/nvm.sh"

echo "⬇️ Instalando Node LTS..."
nvm install --lts
nvm use --lts
nvm alias default lts/*

echo "📦 Instalando Angular CLI..."
npm install -g @angular/cli@19

echo "🧪 Versões instaladas:"
node -v
npm -v
ng version

# -----------------------------
# 🧾 OFFICE
# -----------------------------
echo "🧾 Instalando Office..."

curl -sSL https://github.com/eylenburg/linoffice/raw/refs/heads/main/quickstart.sh -o quickstart.sh

chmod +x quickstart.sh
./quickstart.sh

cd ~/.local/bin/linoffice/ || exit
python3 -m pip install python-dotenv
pip install --upgrade pip
sudo ./setup.sh

# -----------------------------
# 🧹 FINAL
# -----------------------------
echo "🧹 Limpando sistema..."
sudo dnf autoremove -y

echo ""
echo "✅ SETUP FINALIZADO!"
echo "⚠️ Faça logout/login para aplicar Docker e Pyenv"
