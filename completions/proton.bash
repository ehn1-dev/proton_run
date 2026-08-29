#  bash completion for `proton` (proton-run)
#
#  install:  source this file from ~/.bashrc, or drop it in
#            /etc/bash_completion.d/  (or  $XDG_DATA_HOME/bash-completion/completions/proton)

_proton() {
	local cur prev cmds
	cur=${COMP_WORDS[COMP_CWORD]}
	prev=${COMP_WORDS[COMP_CWORD - 1]}
	cmds='run list info kill help'

	case $prev in
		-v|--version)
			local names
			names=$(proton list 2>/dev/null | awk 'NR>1 && $1!="*"{print $2} NR>1 && $1=="*"{print $3}')
			COMPREPLY=($(compgen -W "$names" -- "$cur"))
			return ;;
		-p|--prefix)
			COMPREPLY=($(compgen -d -- "$cur"))
			return ;;
		--runtime)
			COMPREPLY=($(compgen -W 'auto none' -- "$cur"))
			return ;;
	esac

	if ((COMP_CWORD == 1)); then
		COMPREPLY=($(compgen -W "$cmds" -- "$cur"))
		COMPREPLY+=($(compgen -f -X '!*.[eE][xX][eE]' -- "$cur"))
		return
	fi

	case $cur in
		-*) COMPREPLY=($(compgen -W '-v --version -p --prefix -e --env --runtime -n --dry-run -h --help' -- "$cur")) ;;
		*)  COMPREPLY=($(compgen -f -- "$cur")) ;;
	esac
}
complete -o filenames -F _proton proton
