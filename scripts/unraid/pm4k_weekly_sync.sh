#!/bin/bash
#name=PM4K Modern Fork Weekly Sync
#description=Weekly sync of C-i-X-e-l/plex-for-kodi (feat/modern-vertical-ui) with upstream pannal/plex-for-kodi, runs pytest, publishes kodi-repo, and updates local SMB zips.
#arrayStarted=true
#noParity=true

set -euo pipefail

# =============================================================================
# Configuration (edit as needed)
# =============================================================================
FORK_REPO="C-i-X-e-l/plex-for-kodi"
FORK_BRANCH="feat/modern-vertical-ui"
UPSTREAM_REPO="pannal/plex-for-kodi"
UPSTREAM_BRANCH="develop_kodi21"

GIT_AUTHOR_NAME="C-i-X-e-l"
GIT_AUTHOR_EMAIL="294200723+C-i-X-e-l@users.noreply.github.com"

# Persistent work directory on Unraid cache/array (NOT in RAM /tmp)
WORK_DIR="/mnt/user/appdata/pm4k-modern-sync"

# File containing a fine-grained GitHub PAT with Contents: Read & Write on FORK_REPO
# Create once on Unraid:
#   mkdir -p /mnt/user/appdata/pm4k-modern-sync
#   printf '%s\n' 'github_pat_YOUR_TOKEN' > /mnt/user/appdata/pm4k-modern-sync/github_token
#   chmod 600 /mnt/user/appdata/pm4k-modern-sync/github_token
TOKEN_FILE="${WORK_DIR}/github_token"

# Optional Unraid share where installable zips are also copied (leave blank to skip)
SHARE_DIR="/mnt/user/Backup/Kodi/cixel"

# Optional: set to "true" to also ADB-push to idle Shields after a sync
# (Not strictly required: TVs already self-update via PM4K's Modern Fork updater & kodi-repo.)
DEPLOY_TVS="false"
# Space-separated ADB targets when DEPLOY_TVS="true", e.g. "10.10.10.42:5555 10.10.10.43:5555"
TV_TARGETS=""
# When DEPLOY_TVS="true", keep "true" so a scheduled run never restarts Kodi mid-movie
SKIP_IF_KODI_RUNNING="true"

# Set to "1" when running manually to force rebuilding/republishing even if no new upstream commits
FORCE_PUBLISH="${FORCE_PUBLISH:-0}"

BASE_IMAGE="python:3.11-slim"

# =============================================================================
# Helpers
# =============================================================================
unraid_notify() {
    local severity="$1"   # normal | warning | alert
    local subject="$2"
    local description="$3"
    local message="${4:-$description}"
    if [ -x /usr/local/emhttp/webGui/scripts/notify ]; then
        /usr/local/emhttp/webGui/scripts/notify \
            -e "PM4K Modern Fork Sync" \
            -s "$subject" \
            -d "$description" \
            -m "$message" \
            -i "$severity" || true
    fi
    echo "[NOTIFY:${severity}] ${subject} -- ${description}"
}

mkdir -p "$WORK_DIR" "${WORK_DIR}/android-keys"

# Clean up any legacy custom image from earlier versions so Unraid shows no orphaned images
if command -v docker >/dev/null 2>&1; then
    docker image rm pm4k-sync-runner:latest >/dev/null 2>&1 || true
    # Also clean up unused BASE_IMAGE if left behind by an earlier docker build (no-op if any container uses it)
    cleanup_docker_images() {
        docker image rm "$BASE_IMAGE" >/dev/null 2>&1 || true
    }
    trap cleanup_docker_images EXIT
fi

if [ ! -s "$TOKEN_FILE" ]; then
    unraid_notify "alert" \
        "Missing GitHub token" \
        "Create ${TOKEN_FILE} containing a fine-grained GitHub PAT (Contents: Read & Write on ${FORK_REPO}) and chmod 600 it."
    exit 1
fi

GITHUB_TOKEN="$(tr -d '\r\n' < "$TOKEN_FILE")"
if [ -z "$GITHUB_TOKEN" ]; then
    unraid_notify "alert" "Empty GitHub token" "${TOKEN_FILE} is empty."
    exit 1
fi

# Fast host-side upstream SHA check (avoids pulling/running Docker at all when nothing changed)
SHA_FILE="${WORK_DIR}/last_upstream_sha"
if [ "$FORCE_PUBLISH" != "1" ] && [ -s "$SHA_FILE" ] && command -v curl >/dev/null 2>&1; then
    CACHED_SHA="$(tr -d '\r\n' < "$SHA_FILE")"
    REMOTE_SHA="$(curl -fsSL --max-time 15 \
        -H "Accept: application/vnd.github.sha" \
        -H "User-Agent: pm4k-modern-sync" \
        "https://api.github.com/repos/${UPSTREAM_REPO}/commits/${UPSTREAM_BRANCH}" 2>/dev/null || true)"
    if [ -n "$REMOTE_SHA" ] && [ "$REMOTE_SHA" = "$CACHED_SHA" ]; then
        echo "PM4K Modern Fork Sync: Already up to date (${UPSTREAM_REPO}/${UPSTREAM_BRANCH} @ ${REMOTE_SHA:0:8})."
        exit 0
    fi
fi

if ! command -v docker >/dev/null 2>&1; then
    unraid_notify "alert" "Docker not available" "Docker daemon is required to run the isolated sync container."
    exit 1
fi

# Write the worker script into WORK_DIR so container execution stays clean and readable
WORKER_PY="${WORK_DIR}/sync_worker.py"
cat > "$WORKER_PY" <<'PYTHON_EOF'
#!/usr/bin/env python3
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

FORK_REPO = os.environ["FORK_REPO"]
FORK_BRANCH = os.environ["FORK_BRANCH"]
UPSTREAM_REPO = os.environ["UPSTREAM_REPO"]
UPSTREAM_BRANCH = os.environ["UPSTREAM_BRANCH"]
GIT_AUTHOR_NAME = os.environ["GIT_AUTHOR_NAME"]
GIT_AUTHOR_EMAIL = os.environ["GIT_AUTHOR_EMAIL"]
FORCE_PUBLISH = os.environ.get("FORCE_PUBLISH", "0") == "1"
DEPLOY_TVS = os.environ.get("DEPLOY_TVS", "false").lower() == "true"
TV_TARGETS = [t for t in os.environ.get("TV_TARGETS", "").split() if t]
SKIP_IF_RUNNING = os.environ.get("SKIP_IF_KODI_RUNNING", "true").lower() == "true"

REPO_DIR = Path("/work/repo")
SHARE_DIR = Path("/share")
STATUS_FILE = Path("/work/last_status.txt")
SHA_FILE = Path("/work/last_upstream_sha")

ORIGIN_URL = f"https://github.com/{FORK_REPO}.git"
UPSTREAM_URL = f"https://github.com/{UPSTREAM_REPO}.git"

VERSION_RE = re.compile(r'(<addon\b[^>]*\bversion=")([^"]+)(")', re.DOTALL)
MODERN_VER_RE = re.compile(r'^(?P<base>.+?)\+modern\.(?P<rev>\d+)$')


def write_status(kind: str, subject: str, detail: str) -> None:
    STATUS_FILE.write_text(f"{kind}\n{subject}\n{detail}\n", encoding="utf-8")


def run(cmd, cwd=None, check=True, capture=False, env=None):
    merged_env = os.environ.copy()
    if env:
        merged_env.update(env)
    return subprocess.run(
        cmd,
        cwd=str(cwd) if cwd else None,
        check=check,
        text=True,
        capture_output=capture,
        env=merged_env,
    )


def setup_git_askpass() -> Path:
    askpass = Path("/tmp/git_askpass.sh")
    askpass.write_text(
        "#!/bin/sh\n"
        "case \"$1\" in\n"
        "  *Username*) echo 'x-access-token' ;;\n"
        "  *Password*) printf '%s\\n' \"$GITHUB_TOKEN\" ;;\n"
        "esac\n",
        encoding="utf-8",
    )
    os.chmod(askpass, 0o700)
    return askpass


def parse_version(xml_text: str) -> str:
    m = VERSION_RE.search(xml_text)
    if not m:
        raise RuntimeError("Could not find <addon ... version=...> in addon.xml")
    return m.group(2)


def set_version(addon_xml_path: Path, new_version: str) -> None:
    txt = addon_xml_path.read_text(encoding="utf-8")
    m = VERSION_RE.search(txt)
    if not m:
        raise RuntimeError("Could not update version in addon.xml")
    updated = txt[: m.start(2)] + new_version + txt[m.end(2) :]
    addon_xml_path.write_text(updated, encoding="utf-8")


def compute_next_version(our_ver: str, upstream_ver: str) -> str:
    m = MODERN_VER_RE.match(our_ver)
    if m:
        our_base = m.group("base")
        our_rev = int(m.group("rev"))
    else:
        our_base = our_ver
        our_rev = 0
    if upstream_ver != our_base:
        return f"{upstream_ver}+modern.1"
    return f"{our_base}+modern.{our_rev + 1}"


def maybe_bump_theme_version(repo: Path, prev_head: str) -> bool:
    diff = run(
        ["git", "diff", "--name-only", f"{prev_head}..HEAD", "--", "*.xml.tpl"],
        cwd=repo,
        capture=True,
    ).stdout.strip()
    if not diff:
        return False
    util_py = repo / "lib" / "util.py"
    txt = util_py.read_text(encoding="utf-8")
    m = re.search(r"^(THEME_VERSION\s*=\s*)(\d+)", txt, flags=re.MULTILINE)
    if not m:
        return False
    new_tv = int(m.group(2)) + 1
    updated = txt[: m.start(2)] + str(new_tv) + txt[m.end(2) :]
    util_py.write_text(updated, encoding="utf-8")
    print(f"Templates changed in upstream merge -> bumped THEME_VERSION to {new_tv}")
    return True


def main() -> int:
    askpass = setup_git_askpass()
    git_env = {
        "GIT_ASKPASS": str(askpass),
        "GIT_TERMINAL_PROMPT": "0",
    }

    if not (REPO_DIR / ".git").is_dir():
        print(f"Cloning {ORIGIN_URL} ({FORK_BRANCH})...")
        run(
            ["git", "clone", "--branch", FORK_BRANCH, ORIGIN_URL, str(REPO_DIR)],
            env=git_env,
        )

    run(["git", "config", "user.name", GIT_AUTHOR_NAME], cwd=REPO_DIR)
    run(["git", "config", "user.email", GIT_AUTHOR_EMAIL], cwd=REPO_DIR)
    run(["git", "remote", "set-url", "origin", ORIGIN_URL], cwd=REPO_DIR)
    remotes = run(["git", "remote"], cwd=REPO_DIR, capture=True).stdout.split()
    if "upstream" not in remotes:
        run(["git", "remote", "add", "upstream", UPSTREAM_URL], cwd=REPO_DIR)
    else:
        run(["git", "remote", "set-url", "upstream", UPSTREAM_URL], cwd=REPO_DIR)

    # Reset working tree cleanly to origin/FORK_BRANCH
    run(["git", "merge", "--abort"], cwd=REPO_DIR, check=False)
    run(["git", "fetch", "origin", FORK_BRANCH], cwd=REPO_DIR, env=git_env)
    run(["git", "checkout", "-B", FORK_BRANCH, f"origin/{FORK_BRANCH}"], cwd=REPO_DIR)
    run(["git", "clean", "-fd"], cwd=REPO_DIR)

    # Fetch upstream
    print(f"Fetching {UPSTREAM_REPO}/{UPSTREAM_BRANCH}...")
    run(["git", "fetch", "upstream", UPSTREAM_BRANCH], cwd=REPO_DIR, env=git_env)

    upstream_sha = run(
        ["git", "rev-parse", f"upstream/{UPSTREAM_BRANCH}"],
        cwd=REPO_DIR,
        capture=True,
    ).stdout.strip()

    incoming = int(
        run(
            ["git", "rev-list", "--count", f"HEAD..upstream/{UPSTREAM_BRANCH}"],
            cwd=REPO_DIR,
            capture=True,
        ).stdout.strip()
    )
    print(f"Incoming upstream commits: {incoming}")

    if incoming == 0 and not FORCE_PUBLISH:
        SHA_FILE.write_text(upstream_sha + "\n", encoding="utf-8")
        write_status("noop", "Already up to date", f"No new commits on {UPSTREAM_REPO}/{UPSTREAM_BRANCH}.")
        return 0

    addon_xml_path = REPO_DIR / "addon.xml"
    our_ver = parse_version(addon_xml_path.read_text(encoding="utf-8"))
    upstream_addon_xml = run(
        ["git", "show", f"upstream/{UPSTREAM_BRANCH}:addon.xml"],
        cwd=REPO_DIR,
        capture=True,
    ).stdout
    upstream_ver = parse_version(upstream_addon_xml)

    prev_head = run(["git", "rev-parse", "HEAD"], cwd=REPO_DIR, capture=True).stdout.strip()
    commit_summary = ""

    if incoming > 0:
        commit_summary = run(
            ["git", "log", "--oneline", "-n", "15", f"HEAD..upstream/{UPSTREAM_BRANCH}"],
            cwd=REPO_DIR,
            capture=True,
        ).stdout.strip()
        print("Merging upstream commits:\n" + commit_summary)

        merge_res = run(
            ["git", "merge", "--no-edit", f"upstream/{UPSTREAM_BRANCH}"],
            cwd=REPO_DIR,
            check=False,
            capture=True,
        )
        new_ver = compute_next_version(our_ver, upstream_ver)

        if merge_res.returncode != 0:
            unmerged = [
                f.strip()
                for f in run(
                    ["git", "diff", "--name-only", "--diff-filter=U"],
                    cwd=REPO_DIR,
                    capture=True,
                ).stdout.splitlines()
                if f.strip()
            ]
            # Auto-resolve if the ONLY conflict is the expected addon.xml version bump
            if unmerged == ["addon.xml"]:
                print("Auto-resolving expected addon.xml version conflict...")
                run(["git", "checkout", "--theirs", "addon.xml"], cwd=REPO_DIR)
                set_version(addon_xml_path, new_ver)
                run(["git", "add", "addon.xml"], cwd=REPO_DIR)
                run(["git", "commit", "--no-edit"], cwd=REPO_DIR)
            else:
                run(["git", "merge", "--abort"], cwd=REPO_DIR, check=False)
                conflict_list = ", ".join(unmerged) if unmerged else "unknown"
                write_status(
                    "warning",
                    f"Upstream merge conflict ({incoming} commits)",
                    f"Conflicting files: {conflict_list}. Resolve locally via scripts/sync_upstream.ps1.",
                )
                return 2
        else:
            set_version(addon_xml_path, new_ver)
            run(["git", "add", "addon.xml"], cwd=REPO_DIR)
            run(["git", "commit", "--amend", "--no-edit"], cwd=REPO_DIR)

        if maybe_bump_theme_version(REPO_DIR, prev_head):
            run(["git", "add", "lib/util.py"], cwd=REPO_DIR)
            run(["git", "commit", "--amend", "--no-edit"], cwd=REPO_DIR)

        # Run full pytest suite on Linux before pushing anything
        print("Running full pytest suite...")
        test_res = run(["pytest", "-q"], cwd=REPO_DIR, check=False, capture=True)
        print(test_res.stdout)
        if test_res.stderr:
            print(test_res.stderr, file=sys.stderr)
        if test_res.returncode != 0:
            tail = "\n".join(test_res.stdout.splitlines()[-10:])
            write_status(
                "alert",
                f"Upstream sync tests failed ({new_ver})",
                f"Merged {incoming} commits cleanly but pytest failed; nothing was pushed.\n{tail}",
            )
            return 3

        print(f"Pushing {FORK_BRANCH} to origin...")
        run(["git", "push", "origin", FORK_BRANCH], cwd=REPO_DIR, env=git_env)
    else:
        new_ver = our_ver

    # Build zips and publish kodi-repo branch
    print("Building and publishing Kodi repository...")
    run(
        [sys.executable, "scripts/build_kodi_repo.py", "--publish"],
        cwd=REPO_DIR,
        env=git_env,
    )

    dist_dir = REPO_DIR / "dist"
    addon_zip = dist_dir / f"script.plexmod-{new_ver}.zip"
    repo_zip = dist_dir / "repository.cixel.plexmod-1.0.0.zip"

    if SHARE_DIR.is_dir():
        shutil.copy2(addon_zip, SHARE_DIR / addon_zip.name)
        shutil.copy2(repo_zip, SHARE_DIR / repo_zip.name)
        print(f"Copied zips to {SHARE_DIR}")

    deploy_note = ""
    if DEPLOY_TVS and TV_TARGETS:
        deploy_cmd = [
            sys.executable,
            "scripts/deploy_tvs.py",
            "--skip-build",
            "--no-share",
            "--targets",
            *TV_TARGETS,
        ]
        if SKIP_IF_RUNNING:
            deploy_cmd.append("--no-restart")
        dep = run(deploy_cmd, cwd=REPO_DIR, check=False, capture=True)
        print(dep.stdout)
        if dep.stderr:
            print(dep.stderr, file=sys.stderr)
        deploy_note = " Local TV ADB push ran."

    SHA_FILE.write_text(upstream_sha + "\n", encoding="utf-8")
    write_status(
        "normal",
        f"Synced PM4K Modern Fork to v{new_ver}",
        f"Merged {incoming} upstream commit(s), pytest passed, published kodi-repo.{deploy_note}",
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
PYTHON_EOF

EXTRA_APT=""
if [ "$DEPLOY_TVS" = "true" ]; then
    EXTRA_APT="android-tools-adb"
fi

DOCKER_ARGS=(
    run --rm
    -e "FORK_REPO=${FORK_REPO}"
    -e "FORK_BRANCH=${FORK_BRANCH}"
    -e "UPSTREAM_REPO=${UPSTREAM_REPO}"
    -e "UPSTREAM_BRANCH=${UPSTREAM_BRANCH}"
    -e "GIT_AUTHOR_NAME=${GIT_AUTHOR_NAME}"
    -e "GIT_AUTHOR_EMAIL=${GIT_AUTHOR_EMAIL}"
    -e "GITHUB_TOKEN=${GITHUB_TOKEN}"
    -e "FORCE_PUBLISH=${FORCE_PUBLISH}"
    -e "DEPLOY_TVS=${DEPLOY_TVS}"
    -e "TV_TARGETS=${TV_TARGETS}"
    -e "SKIP_IF_KODI_RUNNING=${SKIP_IF_KODI_RUNNING}"
    -e "EXTRA_APT=${EXTRA_APT}"
    -v "${WORK_DIR}:/work"
    -v "${WORK_DIR}/android-keys:/root/.android"
)

if [ -n "$SHARE_DIR" ] && [ -d "$SHARE_DIR" ]; then
    DOCKER_ARGS+=(-v "${SHARE_DIR}:/share")
fi

if [ "$DEPLOY_TVS" = "true" ]; then
    DOCKER_ARGS+=(--network host)
fi

rm -f "${WORK_DIR}/last_status.txt"

set +e
docker "${DOCKER_ARGS[@]}" "$BASE_IMAGE" /bin/sh -ec '
    apt-get update -qq >/dev/null
    apt-get install -y -qq --no-install-recommends git ca-certificates $EXTRA_APT >/dev/null
    pip install -q --no-cache-dir pytest pillow
    exec python3 /work/sync_worker.py
'
RC=$?
set -e

if [ -f "${WORK_DIR}/last_status.txt" ]; then
    STATUS_KIND="$(sed -n '1p' "${WORK_DIR}/last_status.txt")"
    STATUS_SUBJ="$(sed -n '2p' "${WORK_DIR}/last_status.txt")"
    STATUS_BODY="$(sed -n '3,$p' "${WORK_DIR}/last_status.txt")"
    if [ "$STATUS_KIND" = "noop" ]; then
        echo "PM4K Modern Fork Sync: ${STATUS_SUBJ} (${STATUS_BODY})"
    else
        unraid_notify "$STATUS_KIND" "$STATUS_SUBJ" "$STATUS_BODY"
    fi
elif [ "$RC" -ne 0 ]; then
    unraid_notify "alert" "Sync script failed (exit ${RC})" "Check Unraid User Scripts logs for PM4K Modern Fork Weekly Sync."
fi

exit "$RC"
