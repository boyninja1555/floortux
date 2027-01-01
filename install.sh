#!/usr/bin/env bash
set -e

##########################################################################
#                                                                        #
#  [Floortux Installer]        https://github.com/boyninja1555/floortux  #
#  Run on a base Debian 13 installation for best performance & support.  #
#  Heavily customized setups may not be compatible!                      #
#                                                                        #
##########################################################################

ANSI_RESET="\x1b[0m"
ANSI_RED="\x1b[31m"
ANSI_GREEN="\x1b[32m"
ANSI_BLUE="\x1b[34m"

Failure() {
	echo -e "$ANSI_RED[!]$ANSI_RESET $1"
	exit 1
}

Log() {
	echo -e "$ANSI_BLUE[.]$ANSI_RESET $1"
}

Success() {
	echo -e "$ANSI_GREEN[$]$ANSI_RESET $1"
}

Confirm() {
	local response
	read -rp "${1:-?} [y/N] " response
	case "$response" in
		[yY][eE][sS]|[yY]) return 0 ;;
		*) return 1 ;;
	esac
}

Verify() {
	Log "Verifying '$1'"
	if ! command -v $1 > /dev/null 2>&1; then
		Log "Installing '$1'"
		sudo apt-get install $2
		Success "Installed '$1'"
	fi
	Success "Verified '$1'"
}

ARCH=$(uname -m)
case "$ARCH" in
	x86_64|amd64)
		ARCH="x86_64"
		;;
	aarch64|arm64)
		ARCH="arm64"
		;;
esac

# Pre-install notes
echo "The Floortux Installer may ask for credentials to complete package management operations. Enter your password when prompted if you're good with installing required packages."
echo "Every Floortux package is strictly required, therefore will be installed regardless of your input. Maybe look into manual installation if this doesn't sound right?"
if ! Confirm "Continue?"; then
	Log "Canceled"
	exit 0
fi

Log "Verifying 'sudo'"
if ! command -v sudo > /dev/null 2>&1; then
	Failure "Missing 'sudo'! Please install it and ensure 'sudo' is available in \$PATH before retrying."
fi
Success "Verified 'sudo'"

Log "Updating package lists"
sudo apt-get update
Success "Updated package lists"
Log "Upgrading packages"
sudo apt-get upgrade
Success "Upgraded packages"

Log "Cloning floorcfg repo"
if [ -d ~/.floorcfg-repo/ ]; then
    if Confirm "A directory at ~/.floorcfg-repo/ already exists. Use it during further installation?"; then
        Log "Canceled clone"
    else
        Verify "git" "git"
        rm -rf ~/.floorcfg-repo/
        git clone --recurse-submodules https://github.com/boyninja1555/floorcfg.git ~/.floorcfg-repo/
        Log "Cloned floorcfg repo (~/.floorcfg-repo/)"
    fi
else
    Verify "git" "git"
    git clone --recurse-submodules https://github.com/boyninja1555/floorcfg.git ~/.floorcfg-repo/
    Log "Cloned floorcfg repo (~/.floorcfg-repo/)"
fi

Verify "make" "build-essential"
Verify "gcc" "build-essential"
Verify "ld" "build-essential"
Verify "cmake" "cmake"

Log "Compiling floorcfg"
pushd ~/.floorcfg-repo/
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
popd
Success "Compiled floorcfg"

Log "Cloning Floortux repo"
if [ -d ~/.floortux-repo/ ]; then
    if Confirm "A directory at ~/.floortux-repo/ already exists. Use it during further installation?"; then
        Log "Canceled clone"
    else
        Verify "git" "git"
        rm -rf ~/.floortux-repo/
        git clone --recurse-submodules https://github.com/boyninja1555/floortux.git ~/.floortux-repo/
        Log "Cloned Floortux repo (~/.floortux-repo/)"
    fi
else
    Verify "git" "git"
    git clone --recurse-submodules https://github.com/boyninja1555/floortux.git ~/.floortux-repo/
    Log "Cloned Floortux repo (~/.floortux-repo/)"
fi

Log "Compiling Floortux components"
pushd ~/.floortux-repo/
mkdir -p lib/
cp ~/.floorcfg-repo/build/libfloorcfg.a lib/
make
popd
Success "Compiled Floortux components"

Log "Moving Floortux Shell"
sudo mv ~/.floortux-repo/build/shell.elf /usr/bin/ftux.shell
Success "Moved Floortux Shell (/usr/bin/ftux.shell)"

Log "Creating Floortux Shell config"
echo -e "shell {\n\tprompt = \"{user}@{host}:{cwd}# \"\n}" | sudo tee /etc/shell.cfg
Success "Created Floortux Shell config"
