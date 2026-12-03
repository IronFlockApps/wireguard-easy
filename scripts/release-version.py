"""The version shared by release PRs, Git tags, and the IronFlock app."""
import argparse
import re
import subprocess


def version_at(revision):
    text = subprocess.check_output(["git", "show", f"{revision}:VERSION"], text=True)
    number = r"(?:0|[1-9][0-9]*)"
    if not re.fullmatch(rf"{number}\.{number}\.{number}\n?", text):
        raise SystemExit(f"{revision}:VERSION must contain one X.Y.Z version")
    return tuple(map(int, text.strip().split(".")))


def formatted(version):
    return ".".join(map(str, version))


def check(base, head, title):
    version = version_at(head)
    # Introducing VERSION records the current app version without publishing it.
    has_base = subprocess.check_output(["git", "ls-tree", base, "--", "VERSION"])
    previous = version_at(base) if has_base else version
    if version == previous and not title.lower().startswith("release "):
        return
    expected = f"release wireguard-easy v{formatted(version)}"
    if version <= previous or title != expected:
        raise SystemExit(f"A release needs a higher VERSION and PR title '{expected}'")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    bump = commands.add_parser("bump")
    bump.add_argument("base")
    bump.add_argument("level", choices=("major", "minor", "patch"))
    validate = commands.add_parser("check")
    validate.add_argument("base")
    validate.add_argument("head")
    validate.add_argument("title")
    args = parser.parse_args()
    if args.command == "check":
        check(args.base, args.head, args.title)
    else:
        version = list(version_at(args.base))
        index = ("major", "minor", "patch").index(args.level)
        version[index] += 1
        version[index + 1:] = [0] * (2 - index)
        print(formatted(version))
