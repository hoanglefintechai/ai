#!/usr/bin/env bash

set -e

JSON_MODE=false
SHORT_NAME=""
SEVERITY=""
PRIORITY=""
ARGS=()
i=1
while [ $i -le $# ]; do
    arg="${!i}"
    case "$arg" in
        --json)
            JSON_MODE=true
            ;;
        --short-name)
            if [ $((i + 1)) -gt $# ]; then
                echo 'Error: --short-name requires a value' >&2
                exit 1
            fi
            i=$((i + 1))
            next_arg="${!i}"
            # Check if the next argument is another option (starts with --)
            if [[ "$next_arg" == --* ]]; then
                echo 'Error: --short-name requires a value' >&2
                exit 1
            fi
            SHORT_NAME="$next_arg"
            ;;
        --severity)
            if [ $((i + 1)) -gt $# ]; then
                echo 'Error: --severity requires a value' >&2
                exit 1
            fi
            i=$((i + 1))
            next_arg="${!i}"
            if [[ "$next_arg" == --* ]]; then
                echo 'Error: --severity requires a value' >&2
                exit 1
            fi
            SEVERITY="$next_arg"
            ;;
        --priority)
            if [ $((i + 1)) -gt $# ]; then
                echo 'Error: --priority requires a value' >&2
                exit 1
            fi
            i=$((i + 1))
            next_arg="${!i}"
            if [[ "$next_arg" == --* ]]; then
                echo 'Error: --priority requires a value' >&2
                exit 1
            fi
            PRIORITY="$next_arg"
            ;;
        --help|-h)
            echo "Usage: $0 [--json] [--short-name <name>] [--severity <level>] [--priority <level>] <bug_description>"
            echo ""
            echo "Options:"
            echo "  --json              Output in JSON format"
            echo "  --short-name <name> Provide a custom short name (2-4 words) for the branch"
            echo "  --severity <level>  Severity level: Critical, High, Medium, Low"
            echo "  --priority <level>  Priority level: P1, P2, P3, P4"
            echo "  --help, -h          Show this help message"
            echo ""
            echo "Note: Bug fix branches use timestamp format: yyMMddHHmm-fix-bug-name"
            echo ""
            echo "Examples:"
            echo "  $0 'TWAP orders not handling volume correctly' --short-name 'fix-twap-volume' --severity High"
            echo "  $0 'Payment processing timeout' --severity Critical --priority P1"
            exit 0
            ;;
        *)
            ARGS+=("$arg")
            ;;
    esac
    i=$((i + 1))
done

BUG_DESCRIPTION="${ARGS[*]}"
if [ -z "$BUG_DESCRIPTION" ]; then
    echo "Usage: $0 [--json] [--short-name <name>] [--severity <level>] [--priority <level>] <bug_description>" >&2
    exit 1
fi

# Function to find the repository root by searching for existing project markers
find_repo_root() {
    local dir="$1"
    while [ "$dir" != "/" ]; do
        if [ -d "$dir/.git" ] || [ -d "$dir/.specify" ]; then
            echo "$dir"
            return 0
        fi
        dir="$(dirname "$dir")"
    done
    return 1
}

# Function to generate timestamp in yyMMddHHmm format
generate_timestamp() {
    date +"%y%m%d%H%M"
}

# Function to clean and format a branch name
clean_branch_name() {
    local name="$1"
    echo "$name" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-//' | sed 's/-$//'
}

# Resolve repository root. Prefer git information when available, but fall back
# to searching for repository markers so the workflow still functions in repositories that
# were initialised with --no-git.
SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if git rev-parse --show-toplevel >/dev/null 2>&1; then
    REPO_ROOT=$(git rev-parse --show-toplevel)
    HAS_GIT=true
else
    REPO_ROOT="$(find_repo_root "$SCRIPT_DIR")"
    if [ -z "$REPO_ROOT" ]; then
        echo "Error: Could not determine repository root. Please run this script from within the repository." >&2
        exit 1
    fi
    HAS_GIT=false
fi

cd "$REPO_ROOT"

SPECS_DIR="$REPO_ROOT/specs"
mkdir -p "$SPECS_DIR"

# Function to generate branch name with stop word filtering and length filtering
generate_branch_name() {
    local description="$1"

    # Common stop words to filter out
    local stop_words="^(i|a|an|the|to|for|of|in|on|at|by|with|from|is|are|was|were|be|been|being|have|has|had|do|does|did|will|would|should|could|can|may|might|must|shall|this|that|these|those|my|your|our|their|want|need|add|get|set)$"

    # Convert to lowercase and split into words
    local clean_name=$(echo "$description" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/ /g')

    # Filter words: remove stop words and words shorter than 3 chars (unless they're uppercase acronyms in original)
    local meaningful_words=()
    for word in $clean_name; do
        # Skip empty words
        [ -z "$word" ] && continue

        # Keep words that are NOT stop words AND (length >= 3 OR are potential acronyms)
        if ! echo "$word" | grep -qiE "$stop_words"; then
            if [ ${#word} -ge 3 ]; then
                meaningful_words+=("$word")
            elif echo "$description" | grep -q "\b${word^^}\b"; then
                # Keep short words if they appear as uppercase in original (likely acronyms)
                meaningful_words+=("$word")
            fi
        fi
    done

    # If we have meaningful words, use first 3-4 of them
    if [ ${#meaningful_words[@]} -gt 0 ]; then
        local max_words=3
        if [ ${#meaningful_words[@]} -eq 4 ]; then max_words=4; fi

        local result=""
        local count=0
        for word in "${meaningful_words[@]}"; do
            if [ $count -ge $max_words ]; then break; fi
            if [ -n "$result" ]; then result="$result-"; fi
            result="$result$word"
            count=$((count + 1))
        done
        echo "$result"
    else
        # Fallback to original logic if no meaningful words found
        local cleaned=$(clean_branch_name "$description")
        echo "$cleaned" | tr '-' '\n' | grep -v '^$' | head -3 | tr '\n' '-' | sed 's/-$//'
    fi
}

# Function to auto-detect severity from bug description keywords
auto_detect_severity() {
    local description="$1"
    local lower_desc=$(echo "$description" | tr '[:upper:]' '[:lower:]')

    # Critical keywords
    if echo "$lower_desc" | grep -qE '(critical|crash|data loss|security|breach|exploit|down|outage|cannot|impossible)'; then
        echo "Critical"
        return
    fi

    # High keywords
    if echo "$lower_desc" | grep -qE '(urgent|high|blocker|blocking|major|severe|failure|broken|fail)'; then
        echo "High"
        return
    fi

    # Low keywords
    if echo "$lower_desc" | grep -qE '(typo|cosmetic|minor|trivial|nice to have|polish)'; then
        echo "Low"
        return
    fi

    # Default to Medium
    echo "Medium"
}

# Generate branch name - ensure it starts with "fix-"
if [ -n "$SHORT_NAME" ]; then
    # Use provided short name, just clean it up and ensure fix- prefix
    CLEANED_SHORT_NAME=$(clean_branch_name "$SHORT_NAME")
    if [[ "$CLEANED_SHORT_NAME" != fix-* ]]; then
        BRANCH_SUFFIX="fix-${CLEANED_SHORT_NAME}"
    else
        BRANCH_SUFFIX="$CLEANED_SHORT_NAME"
    fi
else
    # Generate from description with smart filtering and add fix- prefix
    GENERATED_NAME=$(generate_branch_name "$BUG_DESCRIPTION")
    BRANCH_SUFFIX="fix-${GENERATED_NAME}"
fi

# Auto-detect severity if not provided
if [ -z "$SEVERITY" ]; then
    SEVERITY=$(auto_detect_severity "$BUG_DESCRIPTION")
fi

# Set default priority based on severity if not provided
if [ -z "$PRIORITY" ]; then
    case "$SEVERITY" in
        Critical) PRIORITY="P1" ;;
        High) PRIORITY="P1" ;;
        Medium) PRIORITY="P2" ;;
        Low) PRIORITY="P3" ;;
        *) PRIORITY="P2" ;;
    esac
fi

# Generate timestamp prefix for branch name
BUG_TIMESTAMP=$(generate_timestamp)
BRANCH_NAME="${BUG_TIMESTAMP}-${BRANCH_SUFFIX}"

# GitHub enforces a 244-byte limit on branch names
# Validate and truncate if necessary
MAX_BRANCH_LENGTH=244
if [ ${#BRANCH_NAME} -gt $MAX_BRANCH_LENGTH ]; then
    # Calculate how much we need to trim from suffix
    # Account for: timestamp (10) + hyphen (1) = 11 chars
    MAX_SUFFIX_LENGTH=$((MAX_BRANCH_LENGTH - 11))

    # Truncate suffix at word boundary if possible
    TRUNCATED_SUFFIX=$(echo "$BRANCH_SUFFIX" | cut -c1-$MAX_SUFFIX_LENGTH)
    # Remove trailing hyphen if truncation created one
    TRUNCATED_SUFFIX=$(echo "$TRUNCATED_SUFFIX" | sed 's/-$//')

    ORIGINAL_BRANCH_NAME="$BRANCH_NAME"
    BRANCH_NAME="${BUG_TIMESTAMP}-${TRUNCATED_SUFFIX}"

    >&2 echo "[specify-bug] Warning: Branch name exceeded GitHub's 244-byte limit"
    >&2 echo "[specify-bug] Original: $ORIGINAL_BRANCH_NAME (${#ORIGINAL_BRANCH_NAME} bytes)"
    >&2 echo "[specify-bug] Truncated to: $BRANCH_NAME (${#BRANCH_NAME} bytes)"
fi

if [ "$HAS_GIT" = true ]; then
    if [ "${DEFER_GIT_BRANCH:-true}" = "false" ]; then
        git checkout -b "$BRANCH_NAME"
    else
        >&2 echo "[specify-bug] Git branch creation deferred until implementation phase"
        >&2 echo "[specify-bug] Planned branch: $BRANCH_NAME"
    fi
else
    >&2 echo "[specify-bug] Warning: Git repository not detected; skipped branch creation for $BRANCH_NAME"
fi

BUG_DIR="$SPECS_DIR/$BRANCH_NAME"
mkdir -p "$BUG_DIR"

TEMPLATE="$REPO_ROOT/.specify/templates/spec-template-bug.md"
SPEC_FILE="$BUG_DIR/spec.md"
if [ -f "$TEMPLATE" ]; then cp "$TEMPLATE" "$SPEC_FILE"; else touch "$SPEC_FILE"; fi

# Set the SPECIFY_BUG environment variable for the current session
export SPECIFY_BUG="$BRANCH_NAME"

if $JSON_MODE; then
    printf '{"BRANCH_NAME":"%s","SPEC_FILE":"%s","BUG_TIMESTAMP":"%s","SEVERITY":"%s","PRIORITY":"%s"}\n' "$BRANCH_NAME" "$SPEC_FILE" "$BUG_TIMESTAMP" "$SEVERITY" "$PRIORITY"
else
    echo "BRANCH_NAME: $BRANCH_NAME"
    echo "SPEC_FILE: $SPEC_FILE"
    echo "BUG_TIMESTAMP: $BUG_TIMESTAMP"
    echo "SEVERITY: $SEVERITY"
    echo "PRIORITY: $PRIORITY"
    echo "SPECIFY_BUG environment variable set to: $BRANCH_NAME"
fi
