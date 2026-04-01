zoom() {
    # ---------------- HELP ----------------
    for arg in "$@"; do
        case "$arg" in
            -h|--help|-help)
                echo "💡 zoom — Interactive git diff tool"
                echo ""
                echo "Usage:"
                echo "  zoom [current_branch] [target|count] [folder] [name]"
                echo ""
                echo "Modes:"
                echo "  PR Mode        zoom . mesh/stage"
                echo "  Last commits   zoom . 5"
                echo "  Interactive    zoom"
                echo "  Staged         zoom --staged"
                echo "  Working tree   zoom --working"
                echo ""
                echo "Options:"
                echo "  --staged       Include staged changes"
                echo "  --working      Include uncommitted changes"
                echo ""
                return 0
                ;;
        esac
    done

    # ---------------- FLAGS ----------------
    local include_staged=false
    local include_working=false

    for arg in "$@"; do
        case "$arg" in
            --staged) include_staged=true ;;
            --working) include_working=true ;;
        esac
    done

	# ---------------- INTERACTIVE MODE ----------------
	if [ -z "$1" ] || [[ "$1" == --* ]]; then
		echo "🎯 Interactive mode..."

		# -------- BRANCH --------
		if command -v fzf >/dev/null; then
			local current=$(git branch --format="%(refname:short)" | fzf --prompt="Select current branch: ")
		else
			echo "Select current branch:"
			select b in $(git branch --format="%(refname:short)"); do
				local current=$b
				break
			done
		fi
		[ -z "$current" ] && return

		# -------- MODE --------
		if command -v fzf >/dev/null; then
			local mode=$(printf "PR\nCOMMITS" | fzf --prompt="Mode: ")
		else
			echo "Choose mode:"
			select m in "PR" "COMMITS"; do
				local mode=$m
				break
			done
		fi
		[ -z "$mode" ] && return

		# -------- TARGET --------
		if [ "$mode" == "PR" ]; then
			if command -v fzf >/dev/null; then
				local target=$(git branch --format="%(refname:short)" | fzf --prompt="Base branch: ")
			else
				echo "Select base branch:"
				select t in $(git branch --format="%(refname:short)"); do
					local target=$t
					break
				done
			fi
		else
			read -p "Enter number of commits: " target
		fi

		# -------- FOLDER --------
		if command -v fzf >/dev/null; then
			if command -v fd >/dev/null; then
				local folder=$(fd -t d | fzf --prompt="Select folder: ")
			else
				local folder=$(find . -type d | fzf --prompt="Select folder: ")
			fi
		else
			read -p "Enter folder (default .): " folder
		fi

		folder=${folder:-"."}
		# -------- NAME INPUT --------
		local ts=$(date +%s)
        read -p "📝 Enter name prefix (optional): " prefix
        prefix=${prefix:-zoom}
        local name="${prefix}_${ts}"

	else
		# ---------------- NORMAL MODE ----------------
		local current=$1
		[ "$current" == "." ] && current=$(git branch --show-current)

		local target=$2
		local folder=${3:-"."}
		
		# -------- NAME INPUT --------
		local ts=$(date +%s)
		local name=${4:-"zoom_${ts}"}
    fi
	
	# ---------------- VALIDATION ----------------<check
    if [ -z "$current" ]; then
        echo "❌ No branch selected"
        return 1
    fi
	
    local dump_path="${DUMP:-$HOME/git_dumps}"
    mkdir -p "$dump_path"

    local diff_cmd=""

    # ---------------- MODE HANDLING ----------------
    if [ "$include_staged" = true ]; then
        diff_cmd="git diff --cached"
        echo "🟡 Using staged changes..."
    elif [ "$include_working" = true ]; then
        diff_cmd="git diff"
        echo "🟠 Using working directory changes..."
    else
        if [[ "$target" =~ ^[0-9]+$ ]]; then
            echo "🔍 Last $target commits on $current"
            diff_cmd="git diff $current~$target $current"
        else
            local count=$(git rev-list --count "$target..$current")
            echo "🚀 $count commits from $current (base: $target)"
            diff_cmd="git diff $current~$count $current"
        fi
    fi

    # ---------------- PREVIEW ----------------
    echo ""
    echo "👀 Preview (press q to exit):"
    echo "----------------------------------"

    GIT_PAGER="less -R" eval "$diff_cmd --color=always -- $folder"

    echo ""
    read -p "💾 Save this diff? (y/n): " confirm

    if [[ "$confirm" != "y" ]]; then
        echo "❌ Cancelled"
        return
    fi

    # ---------------- SAVE ----------------
    eval "$diff_cmd -- $folder" > "$dump_path/$name.diff"

    if [ -s "$dump_path/$name.diff" ]; then
        echo "✅ Saved: $dump_path/$name.diff"
    else
        echo "❌ Empty diff, not saved"
        rm -f "$dump_path/$name.diff"
    fi
}


# Allow running as script
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    zoom "$@"
fi
