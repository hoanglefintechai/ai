#!/usr/bin/env bash

set -e

JSON_MODE=false
SHORT_NAME=""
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
        --help|-h)
            echo "Usage: $0 [--json] [--short-name <name>] <issue_description>"
            echo ""
            echo "Options:"
            echo "  --json              Output in JSON format"
            echo "  --short-name <name> Provide a custom short name (2-4 words) for the check"
            echo "  --help, -h          Show this help message"
            echo ""
            echo "Note: Check directories use timestamp format: yyMMddHHmm-check-issue-name"
            echo ""
            echo "Examples:"
            echo "  $0 'SSI token expiration issue' --short-name 'ssi-token-expired'"
            echo "  $0 'Performance degradation in order processing'"
            exit 0
            ;;
        *)
            ARGS+=("$arg")
            ;;
    esac
    i=$((i + 1))
done

ISSUE_DESCRIPTION="${ARGS[*]}"
if [ -z "$ISSUE_DESCRIPTION" ]; then
    echo "Usage: $0 [--json] [--short-name <name>] <issue_description>" >&2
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

# Function to clean and format a name
clean_name() {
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

# Function to generate name with stop word filtering
generate_name() {
    local description="$1"

    # Common stop words to filter out
    local stop_words="^(i|a|an|the|to|for|of|in|on|at|by|with|from|is|are|was|were|be|been|being|have|has|had|do|does|did|will|would|should|could|can|may|might|must|shall|this|that|these|those|my|your|our|their|want|need|add|get|set)$"

    # Convert to lowercase and split into words
    local clean=$(echo "$description" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/ /g')

    # Filter words: remove stop words and words shorter than 3 chars
    local meaningful_words=()
    for word in $clean; do
        # Skip empty words
        [ -z "$word" ] && continue

        # Keep words that are NOT stop words AND length >= 3
        if ! echo "$word" | grep -qiE "$stop_words"; then
            if [ ${#word} -ge 3 ]; then
                meaningful_words+=("$word")
            elif echo "$description" | grep -q "\b${word^^}\b"; then
                # Keep short words if they appear as uppercase in original (likely acronyms)
                meaningful_words+=("$word")
            fi
        fi
    done

    # Use first 3-4 meaningful words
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
        local cleaned=$(clean_name "$description")
        echo "$cleaned" | tr '-' '\n' | grep -v '^$' | head -3 | tr '\n' '-' | sed 's/-$//'
    fi
}

# Generate directory name with "check-" prefix
if [ -n "$SHORT_NAME" ]; then
    # Use provided short name, just clean it up and ensure check- prefix
    CLEANED_SHORT_NAME=$(clean_name "$SHORT_NAME")
    if [[ "$CLEANED_SHORT_NAME" != check-* ]]; then
        NAME_SUFFIX="check-${CLEANED_SHORT_NAME}"
    else
        NAME_SUFFIX="$CLEANED_SHORT_NAME"
    fi
else
    # Generate from description with smart filtering and add check- prefix
    GENERATED_NAME=$(generate_name "$ISSUE_DESCRIPTION")
    NAME_SUFFIX="check-${GENERATED_NAME}"
fi

# Generate timestamp prefix
CHECK_TIMESTAMP=$(generate_timestamp)
DIR_NAME="${CHECK_TIMESTAMP}-${NAME_SUFFIX}"

# GitHub enforces a 244-byte limit on names (we're not creating branches, but keeping consistency)
MAX_NAME_LENGTH=244
if [ ${#DIR_NAME} -gt $MAX_NAME_LENGTH ]; then
    # Calculate how much we need to trim from suffix
    # Account for: timestamp (10) + hyphen (1) = 11 chars
    MAX_SUFFIX_LENGTH=$((MAX_NAME_LENGTH - 11))

    # Truncate suffix at word boundary if possible
    TRUNCATED_SUFFIX=$(echo "$NAME_SUFFIX" | cut -c1-$MAX_SUFFIX_LENGTH)
    # Remove trailing hyphen if truncation created one
    TRUNCATED_SUFFIX=$(echo "$TRUNCATED_SUFFIX" | sed 's/-$//')

    ORIGINAL_DIR_NAME="$DIR_NAME"
    DIR_NAME="${CHECK_TIMESTAMP}-${TRUNCATED_SUFFIX}"

    >&2 echo "[specify-check] Warning: Directory name exceeded 244-byte limit"
    >&2 echo "[specify-check] Original: $ORIGINAL_DIR_NAME (${#ORIGINAL_DIR_NAME} bytes)"
    >&2 echo "[specify-check] Truncated to: $DIR_NAME (${#DIR_NAME} bytes)"
fi

# Note: We do NOT create git branches for checks (they're investigation only)
if [ "$HAS_GIT" = true ]; then
    >&2 echo "[specify-check] No git branch created (checks are investigation only)"
else
    >&2 echo "[specify-check] Warning: Git repository not detected"
fi

CHECK_DIR="$SPECS_DIR/$DIR_NAME"
mkdir -p "$CHECK_DIR"

TEMPLATE="$REPO_ROOT/.specify/templates/check-template.md"
CHECK_FILE="$CHECK_DIR/check.md"
if [ -f "$TEMPLATE" ]; then cp "$TEMPLATE" "$CHECK_FILE"; else touch "$CHECK_FILE"; fi

# Set the SPECIFY_CHECK environment variable for the current session
export SPECIFY_CHECK="$DIR_NAME"

if $JSON_MODE; then
    printf '{"DIR_NAME":"%s","CHECK_FILE":"%s","CHECK_TIMESTAMP":"%s"}\n' "$DIR_NAME" "$CHECK_FILE" "$CHECK_TIMESTAMP"
else
    echo "DIR_NAME: $DIR_NAME"
    echo "CHECK_FILE: $CHECK_FILE"
    echo "CHECK_TIMESTAMP: $CHECK_TIMESTAMP"
    echo "SPECIFY_CHECK environment variable set to: $DIR_NAME"
fi
