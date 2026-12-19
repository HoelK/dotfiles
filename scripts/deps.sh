#!/bin/bash

# Installs the programs and fonts the configs use (Arch based systems only).
# Packages come from the pacman repos, the ones that aren't in them from the AUR
# (with paru or yay). Already installed packages are skipped (--needed).
# Exit code: 0 everything was installed, 1 something couldn't be installed, 2 error

# shellcheck source=common.sh
source "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/common.sh"

optional=false
dry_run=false

while [[ $# -gt 0 ]]; do
	case "$1" in
		-o|--optional)	optional=true;	shift ;;
		-n|--dry-run)	dry_run=true;	shift ;;
		-h|--help)
			echo "Usage: $0 [-o|--optional] [-n|--dry-run]"
			echo "  Installs the programs and fonts the configs use."
			echo "  -o, --optional    also install the optional programs"
			echo "  -n, --dry-run     print what would be installed, change nothing"
			exit 0 ;;
		-*)	echo "Unknown option: $1"	>&2;	exit 2 ;;
		*)	echo "Unknown argument $1"	>&2;	exit 2 ;;
	esac
done

#####################
##### VARIABLES #####
#####################

# Packages the configs need: "package|commands check.sh looks for"
# Keep it in sync with PROGRAMS in check.sh (the tests check it)
PACKAGES=(
	"hyprland|Hyprland start-hyprland"
	"hyprpaper|hyprpaper"
	"hyprlock|hyprlock"
	"waybar|waybar"
	"kitty|kitty"
	"fuzzel|fuzzel"
	"wlogout|wlogout"						# AUR on Arch, in the CachyOS repos
	"firefox|firefox"
	"hyprshot|hyprshot"
	"wireplumber|wpctl"
	"playerctl|playerctl"
	"zsh|zsh"
	"tmux|tmux"
	"neovim|nvim"
	"git|git"
	"tree-sitter-cli|tree-sitter"
	"fontconfig|fc-list"
	"curl|curl"								# downloads Monocraft
	"ttf-nerd-fonts-symbols|"				# the icons
)

# Packages the rice works without: "package|commands check.sh looks for"
# Keep it in sync with OPTIONAL in check.sh
OPTIONAL_PACKAGES=(
	"hyprshutdown|hyprshutdown"
	"keepassxc|keepassxc"
	"steam|steam"							# needs the [multilib] repo enabled
	"opentabletdriver|otd-daemon"			# AUR on Arch, in the CachyOS repos
	"tlp|tlp"
)

# Monocraft isn't packaged in the Arch repos: it's downloaded from its releases
MONOCRAFT_VERSION="v4.2.1"
MONOCRAFT_URL="https://github.com/IdreesInc/Monocraft/releases/download/${MONOCRAFT_VERSION}/Monocraft.ttc"
fonts_dir="${share}fonts/"

failed=0	# steps that failed

#################
##### UTILS #####
#################

#$1	logs
#$2	cmd
#	The rests are cmd arguments
# Like run_and_log, but only prints the command with --dry-run
function step {
	local log="$1"; shift
	if [[ "${dry_run}" == true ]]; then
		echo "${INFO} Would run: $*"
		return 0
	fi
	run_and_log "${log}" "$@"
}

#$1 name of a "package|commands" array
# Prints the packages in it, one per line
function packages_of {
	local -n entries="$1"
	local entry
	for entry in "${entries[@]}"; do
		echo "${entry%%|*}"
	done
}

####################
##### PACKAGES #####
####################

#$@ packages to install
function install_packages {
	local pkg helper repo=() aur=()

	# What pacman doesn't know comes from the AUR
	for pkg in "$@"; do
		if pacman -Si "${pkg}" >/dev/null 2>&1; then
			repo+=("${pkg}")
		else
			aur+=("${pkg}")
		fi
	done

	if (( ${#repo[@]} > 0 )); then
		echo "${INFO} From the pacman repos: ${repo[*]}"
		[[ "${dry_run}" == true ]] || echo "${INFO} pacman needs root, sudo may ask for your password"
		step "Installing the packages from the pacman repos" sudo pacman -S --needed "${repo[@]}" || (( ++failed ))
	fi

	(( ${#aur[@]} > 0 )) || return 0
	echo "${INFO} From the AUR: ${aur[*]}"
	for helper in paru yay; do
		if command -v "${helper}" >/dev/null; then
			step "Installing the packages from the AUR with ${helper}" "${helper}" -S --needed "${aur[@]}" || (( ++failed ))
			return
		fi
	done
	echo "${FAIL} No AUR helper (paru or yay) found, install these by hand: ${aur[*]}"
	(( ++failed ))
}

#################
##### FONTS #####
#################

function install_monocraft {
	local tmp

	if command -v fc-list >/dev/null && [[ -n "$(fc-list Monocraft family)" ]]; then
		echo "${INFO} Monocraft is already installed"
		return 0
	fi
	if [[ "${dry_run}" == true ]]; then
		echo "${INFO} Would download ${MONOCRAFT_URL} to ${fonts_dir}"
		return 0
	fi

	# Downloaded next to its destination, then moved: a failed download leaves nothing behind
	if mkdir -p "${fonts_dir}" &&
		tmp=$(mktemp "${fonts_dir}.Monocraft.XXXXXX") &&
		curl -fsSL -o "${tmp}" "${MONOCRAFT_URL}" &&
		mv "${tmp}" "${fonts_dir}Monocraft.ttc"; then
		echo "${SUCCESS} Installed Monocraft ${MONOCRAFT_VERSION} to ${fonts_dir}"
		fc-cache -f "${fonts_dir}" >/dev/null 2>&1
	else
		[[ -n "${tmp:-}" ]] && rm -f "${tmp}"
		echo "${FAIL} Couldn't download Monocraft from ${MONOCRAFT_URL}"
		(( ++failed ))
	fi
}

##################
##### SCRIPT #####
##################

if ! command -v pacman >/dev/null; then
	echo "${FAIL} pacman not found: deps.sh only works on Arch based systems" >&2
	echo "Install by hand what \`make check\` reports as missing." >&2
	exit 2
fi

mapfile -t packages < <(packages_of PACKAGES)
if [[ "${optional}" == true ]]; then
	mapfile -t -O "${#packages[@]}" packages < <(packages_of OPTIONAL_PACKAGES)
fi

install_packages "${packages[@]}"
install_monocraft

echo
if (( failed == 0 )); then
	echo "${INFO} Done, run \`make check\` to see what the rice still misses"
	exit 0
fi
echo "${INFO} ${failed} step(s) failed, see the FAIL lines above"
exit 1
