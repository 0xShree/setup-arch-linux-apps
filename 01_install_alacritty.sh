#!/usr/bin/bash

bold=$(tput bold)
normal=$(tput sgr0)

#List of packages
list_of_packages=("git" "zsh" "alacritty" "ttf-hack" "ttf-hack-nerd")

function install_packages(){
	echo ""
	echo "The following packages will be installed"
	echo ""
	echo "########################################"
	for package in "${list_of_packages[@]}"; do
		echo -e "${bold}${package}${normal}"

	done
	echo "########################################"
	read -p "Do you want to install them now? (y/n) " -n 1 -r
	echo ""

	if [[ $REPLY =~ ^[Yy]$ ]]; then
		sudo pacman -Syu --noconfirm "${list_of_packages[@]}"

		# Check for installation success
		if [ $? -eq 0 ]; then

			echo ""
			tput setaf 10
			echo "############################################"
			echo "Package installation completed successfully."
			echo "############################################"
			tput sgr0
			echo ""

			return 0
		else
			echo ""
			tput setaf 1
			echo "##############################################"
			echo "An error occurred during package installation."
			echo "##############################################"
			tput sgr0
			echo ""
			return 1
		fi
	else
		echo ""
		tput setaf 1
		echo "#####################################"
		echo "Packages were not installed. Exiting."
		echo "#####################################"
		tput sgr0
	return 1
	fi
}

function setup_alacritty(){

	# 1. Check for Git
	if ! command -v git &> /dev/null; then
		echo ""
		tput setaf 1
		echo "#################################################################"
		echo "Error: 'git' command not found. Please install Git and try again."
		echo "#################################################################"
		tput sgr0
		exit 1
	fi

	# 2. Setup oh my zsh
	echo ""
	if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
		echo "Installing OhMyZsh"
		sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
	else
		echo "OhMyZsh already present"
	fi

	omz_plugins=("zsh-autosuggestions, " "zsh-syntax-highlighting, " "fast-syntax-highlighting")
	echo ""
	echo "Installing OhMyZsh plugins"
	echo "${omz_plugins[@]}"
	PLUGINS_DIR="$HOME/.oh-my-zsh/custom/plugins"
	ZSH_CUSTOM="$HOME/.oh-my-zsh"
	mkdir -p "$PLUGINS_DIR"
	git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git $PLUGINS_DIR/zsh-autosuggestions
	git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git $PLUGINS_DIR/zsh-syntax-highlighting
	git clone --depth=1 https://github.com/zdharma-continuum/fast-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fast-syntax-highlighting


	# 3. Clone dotfiles repository
	REPO_URL="https://github.com/0xShree/dotfiles"
	REPO_NAME=$(basename "$REPO_URL" .git)
	ZSHRC_DEST_PATH="$HOME/.zshrc"
	ALACRITTY_DEST_PATH="$HOME/.config/alacritty/alacritty.toml"
	echo "Cloning repository from '$REPO_URL'..."
	if ! git clone "$REPO_URL"; then
		echo ""
		tput setaf 1
		echo "######################################"
		echo "Error: Failed to clone the repository."
		echo "######################################"
		tput sgr0
		exit 1
	fi

	# 4. Handle the existing dotfiles files
	TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
	if [ -f "$ZSHRC_DEST_PATH" ]; then
		BACKUP_PATH="${ZSHRC_DEST_PATH}.bak_${TIMESTAMP}"
		echo "Existing '$ZSHRC_DEST_PATH' found. Creating a backup at '$BACKUP_PATH'."

		# Use 'cp' to create a backup of the existing file.
		if ! cp "$ZSHRC_DEST_PATH" "$BACKUP_PATH"; then
			echo ""
			tput setaf 1
			echo "###########################################"
			echo "Error: Failed to create a backup. Aborting."
			echo "###########################################"
			rm -rf "$REPO_NAME"
			tput sgr0
			exit 1
		fi
	fi

	if [ -f "$ALACRITTY_DEST_PATH" ]; then
		BACKUP_PATH="${ALACRITTY_DEST_PATH}.bak_${TIMESTAMP}"
		echo "Existing '$ALACRITTY_DEST_PATH' found. Creating a backup at '$BACKUP_PATH'."

		# Use 'cp' to create a backup of the existing file.
		if ! cp "$ALACRITTY_DEST_PATH" "$BACKUP_PATH"; then
			echo ""
			tput setaf 1
			echo "###########################################"
			echo "Error: Failed to create a backup. Aborting."
			echo "###########################################"
			rm -rf "$REPO_NAME"
			tput sgr0
			exit 1
		fi
	fi

	# 5. Copy the new dotfiles from the cloned repository
	echo "Copying new .zshrc file from '$REPO_NAME' to '$ZSHRC_DEST_PATH'."
	if ! cp "${REPO_NAME}/.zshrc" "$ZSHRC_DEST_PATH"; then
		echo ""
		tput setaf 1
		echo "####################################################"
		echo "Error: Failed to copy the new .zshrc file. Aborting."
		echo "####################################################"
		rm -rf "$REPO_NAME"
		tput sgr0
		exit 1
	fi

	echo "Copying new alacritty.toml file from '$REPO_NAME' to '$ALACRITTY_DEST_PATH'."
	if ! cp "${REPO_NAME}/.config/alacritty/alacritty.toml" "$ALACRITTY_DEST_PATH"; then
		echo ""
		tput setaf 1
		echo "############################################################"
		echo "Error: Failed to copy the new alacritty.toml file. Aborting."
		echo "############################################################"
		rm -rf "$REPO_NAME"
		tput sgr0
		exit 1
	fi



	# 6. Clean up
	rm -rf "$REPO_NAME"
	tput setaf 10
	echo ""
	echo "#########################"
	echo "Alacritty setup completed"
	echo "#########################"
	tput sgr0

	sudo chsh $USER -s /bin/zsh
	echo -e "${bold}Now log out${normal}"

}

install_packages
setup_alacritty
