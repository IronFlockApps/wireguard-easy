default:
    @just --list

# Squash the feature PR after its release checks pass.
[positional-arguments]
merge title="":
    @bash scripts/release-pr.sh merge "$1"

# Open a release PR and follow publication after the merge.
release-patch:
    @bash scripts/release-pr.sh patch

release-minor:
    @bash scripts/release-pr.sh minor

release-major:
    @bash scripts/release-pr.sh major
