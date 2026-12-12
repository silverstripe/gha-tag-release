# Tag release support logic used by action.yml - sourced rather than executed
# Requires jq, and grep with -P support

# Prints the highest stable semver tag e.g. 1.2.10 from a GitHub API list of matching refs
# Prints nothing and returns non-zero if there is no stable semver tag, so call it with || true
# $1 - path to a JSON array of refs from the GitHub API matching-refs endpoint
latest_tag() {
    jq -r '.[].ref' "$1" | grep -Po '(?<=^refs\/tags\/)[0-9]+\.[0-9]+\.[0-9]+$' | sort -V -r | head -n 1
}

# Prints 1 if any commit message is relevant for releasing, otherwise 0
# Messages starting with Merge, MNT or DOC are not considered relevant
# $1 - path to a file with a commit message on each line
has_things_to_release() {
    local COMMITS_PATH=$1
    local HAS_THINGS_TO_RELEASE
    local line
    # Parse comits one line at a time
    HAS_THINGS_TO_RELEASE=0
    while IFS="" read -r line || [[ -n $line ]]; do
      # Remove any leading bullet points
      line="${line#\* }"
      line="${line#\-}"
      line="${line# }"
      if ! [[ "$line" =~ ^(Merge|MNT|DOC) ]] && ! [[ $line =~ ^[[:space:]]*$ ]]; then
        HAS_THINGS_TO_RELEASE=1
        break
      fi
    done < "$COMMITS_PATH"
    echo "$HAS_THINGS_TO_RELEASE"
}
