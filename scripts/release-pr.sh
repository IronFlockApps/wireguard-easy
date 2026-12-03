#!/usr/bin/env bash
# The private repository has no GitHub required checks or server-side auto-merge.
# Watch the PR workflow on the feature commit before asking GitHub to squash that head.
set -euo pipefail

die() { echo "$*" >&2; exit 1; }

watch_run() {
    local event=$1 branch=$2 sha=$3 workflow=$4 run
    for _ in {1..30}; do
        run=$(gh run list --event "$event" --branch "$branch" --commit "$sha" \
            --json databaseId,workflowName --jq ".[] | select(.workflowName == \"$workflow\") | .databaseId" | sed -n '1p')
        if [[ -n $run ]]; then
            gh run watch "$run" --exit-status
            return
        fi
        sleep 5
    done
    die "No $workflow run appeared for $sha. Check GitHub Actions."
}

level=${1:?expected merge, patch, minor or major}
[[ -z $(git status --porcelain) ]] || die 'Commit your work before opening the PR.'
gh api user --silent
branch=$(git symbolic-ref --quiet --short HEAD) || die 'Switch to main or a feature branch.'
git fetch --quiet origin main
base=$(git rev-parse origin/main)
git merge-base --is-ancestor "$base" HEAD || die 'Update your branch from origin/main first.'

if [[ $level == merge ]]; then
    [[ $branch != main && $(git rev-parse HEAD) != "$base" ]] || die 'Run just merge on a feature branch with commits.'
    title=${2:-$(git log --reverse --format=%s "$base"..HEAD | sed -n '1p')}
    [[ $(git diff --name-only "$base" HEAD -- VERSION) == '' || -z $(git ls-tree "$base" -- VERSION) ]] || die 'Use a release recipe to bump VERSION.'
else
    next=$(python3 scripts/release-version.py bump "$base" "$level")
    title="release wireguard-easy v$next"
    if [[ $branch == main ]]; then
        [[ $(git rev-parse HEAD) == "$base" ]] || die 'Move local main commits onto a feature branch first.'
        branch="release/v$next"
        git switch -c "$branch"
    fi
    printf '%s\n' "$next" > VERSION
    if ! git diff --quiet -- VERSION; then
        git commit -m "$title" -- VERSION
    fi
fi

head=$(git rev-parse HEAD)
python3 scripts/release-version.py check "$base" "$head" "$title"
pr=$(gh pr list --base main --head "$branch" --state open --json number --jq '.[0].number // empty')
if [[ -n $pr ]]; then
    gh pr edit "$pr" --title "$title"
fi
git push -u origin "$branch"
if [[ -z $pr ]]; then
    pr=$(gh pr create --base main --head "$branch" --title "$title" --body-file - <<<"$title")
fi
echo "Waiting for PR checks on $head ($pr)"
watch_run pull_request "$branch" "$head" 'Release checks'
[[ $(git ls-remote origin refs/heads/main | cut -f1) == "$base" ]] || die 'main moved while CI ran. Update this branch and run the recipe again.'
gh pr merge "$pr" --squash --subject "$title" --match-head-commit "$head"
# Match the shared recipes' usual handoff to an up-to-date main. Leave a
# divergent local main alone and retain the feature branch.
git fetch --quiet origin main
if git merge-base --is-ancestor main origin/main && git switch main; then
    git merge --ff-only origin/main
fi
if [[ $level != merge ]]; then
    sha=$(gh pr view "$pr" --json mergeCommit --jq '.mergeCommit.oid')
    watch_run push main "$sha" 'Publish wireguard-easy'
    git fetch origin tag "v$next"
fi
