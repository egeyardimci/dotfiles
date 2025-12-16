#!/bin/bash

# Mac Terminal Setup Script
# Author: Ege Yardimci
# Description: Automated setup for terminal environment with dotfiles

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print functions
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}➜${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "This script is designed for macOS only!"
    exit 1
fi

print_info "Starting Mac Terminal Setup..."
echo ""

# Step 1: Install Homebrew
print_info "Step 1: Installing Homebrew..."
if command -v brew &> /dev/null; then
    print_success "Homebrew already installed"
else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/usr/local/bin/brew shellenv)"
    fi
    
    print_success "Homebrew installed"
fi
echo ""

# Step 2: Install essential tools via Homebrew
print_info "Step 2: Installing essential tools..."
brew install fzf starship git
print_success "Essential tools installed"
echo ""

# Step 3: Install Nerd Font
print_info "Step 3: Installing MesloLG Nerd Font..."
brew tap homebrew/cask-fonts
brew install --cask font-meslo-lg-nerd-font
print_success "MesloLG Nerd Font installed"
print_warning "Remember to set your terminal font to 'MesloLGS NF' in Terminal Preferences!"
echo ""

# Step 4: Install Oh My Zsh
print_info "Step 4: Installing Oh My Zsh..."
if [ -d "$HOME/.oh-my-zsh" ]; then
    print_success "Oh My Zsh already installed"
else
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    print_success "Oh My Zsh installed"
fi
echo ""

# Step 5: Clone dotfiles
print_info "Step 5: Cloning dotfiles repository..."
if [ -d "$HOME/dotfiles" ]; then
    print_warning "Dotfiles directory already exists, skipping clone"
else
    git clone https://github.com/egeyardimci/dotfiles.git "$HOME/dotfiles"
    print_success "Dotfiles cloned"
fi
echo ""

# Step 6: Backup existing configs
print_info "Step 6: Backing up existing configurations..."
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="$HOME/.config_backup_$TIMESTAMP"
mkdir -p "$BACKUP_DIR"

if [ -f "$HOME/.zshrc" ]; then
    mv "$HOME/.zshrc" "$BACKUP_DIR/.zshrc.backup"
    print_success "Backed up .zshrc"
fi

if [ -f "$HOME/.gitconfig" ]; then
    mv "$HOME/.gitconfig" "$BACKUP_DIR/.gitconfig.backup"
    print_success "Backed up .gitconfig"
fi

if [ -f "$HOME/.config/starship.toml" ]; then
    mv "$HOME/.config/starship.toml" "$BACKUP_DIR/starship.toml.backup"
    print_success "Backed up starship.toml"
fi
echo ""

# Step 7: Create symlinks
print_info "Step 7: Creating symlinks to dotfiles..."
ln -sf "$HOME/dotfiles/linux/.zshrc" "$HOME/.zshrc"
print_success "Linked .zshrc"

ln -sf "$HOME/dotfiles/.gitconfig" "$HOME/.gitconfig"
print_success "Linked .gitconfig"

mkdir -p "$HOME/.config"
ln -sf "$HOME/dotfiles/starship.toml" "$HOME/.config/starship.toml"
print_success "Linked starship.toml"

if [ -d "$HOME/dotfiles/linux/fzf" ]; then
    ln -sf "$HOME/dotfiles/linux/fzf" "$HOME/.config/fzf"
    print_success "Linked fzf config"
fi
echo ""

# Step 8: Install Zsh plugins
print_info "Step 8: Installing Zsh plugins..."

# zsh-autosuggestions
if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
    print_success "zsh-autosuggestions already installed"
else
    git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
    print_success "Installed zsh-autosuggestions"
fi

# zsh-syntax-highlighting
if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
    print_success "zsh-syntax-highlighting already installed"
else
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
    print_success "Installed zsh-syntax-highlighting"
fi

# zsh-z
if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-z" ]; then
    print_success "zsh-z already installed"
else
    git clone https://github.com/agkozak/zsh-z ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-z
    print_success "Installed zsh-z"
fi

# zsh-history-substring-search
if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search" ]; then
    print_success "zsh-history-substring-search already installed"
else
    git clone https://github.com/zsh-users/zsh-history-substring-search ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search
    print_success "Installed zsh-history-substring-search"
fi
echo ""

# Step 9: Setup fzf key bindings
print_info "Step 9: Setting up fzf key bindings..."
$(brew --prefix)/opt/fzf/install --key-bindings --completion --no-update-rc
print_success "fzf key bindings configured"
echo ""

# Step 10: Configure Git
print_info "Step 10: Configuring Git..."
read -p "Enter your Git name (e.g., Ege Yardimci): " git_name
read -p "Enter your Git email (e.g., ege.yardimci@sabanciuniv.edu): " git_email

git config --global user.name "$git_name"
git config --global user.email "$git_email"
git config --global credential.helper osxkeychain

print_success "Git configured with name: $git_name"
print_success "Git configured with email: $git_email"
echo ""

# Final message
echo ""
echo "=========================================="
print_success "Setup Complete! 🎉"
echo "=========================================="
echo ""
print_info "Next steps:"
echo "  1. Close this terminal and open a new one"
echo "  2. Set your terminal font to 'MesloLGS NF' in Preferences"
echo "     Terminal → Preferences → Profiles → Text → Font"
echo "  3. Your old configs are backed up in: $BACKUP_DIR"
echo ""
print_info "Git credentials:"
echo "  - Next time you push/pull, use your GitHub Personal Access Token"
echo "  - It will be saved in macOS Keychain automatically"
echo ""
print_info "Installed features:"
echo "  ✓ Oh My Zsh with custom plugins"
echo "  ✓ Starship prompt"
echo "  ✓ fzf fuzzy finder"
echo "  ✓ MesloLG Nerd Font"
echo "  ✓ Your personal dotfiles"
echo ""
print_warning "Remember to restart your terminal for all changes to take effect!"
echo ""