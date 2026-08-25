#!/usr/bin/env bash
# Push MatchPlane challenge work to pashippercode/matchplane main,
# then open PR: pashippercode:main → LIghtJUNction/matchplane:main
#
# Auth (first match wins):
#   1) PASHIPPERCODE_GITHUB_TOKEN env
#   2) GH_TOKEN env (must be pashippercode)
#   3) gh auth login session as pashippercode
set -euo pipefail

UPSTREAM="LIghtJUNction/matchplane"
FORK_USER="${FORK_USER:-pashippercode}"
FORK_REPO="${FORK_USER}/matchplane"
FEATURE_BRANCH="cursor/challenge-11-participation-897f"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TOKEN="${PASHIPPERCODE_GITHUB_TOKEN:-${GH_TOKEN:-}}"
if [[ -n "${TOKEN}" ]]; then
  export GH_TOKEN="${TOKEN}"
  export GITHUB_TOKEN="${TOKEN}"
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Need auth: set PASHIPPERCODE_GITHUB_TOKEN or run: gh auth login (${FORK_USER})" >&2
  exit 1
fi

LOGIN="$(gh api user -q .login)"
if [[ "${LOGIN}" != "${FORK_USER}" ]]; then
  echo "Logged in as ${LOGIN}, expected ${FORK_USER}." >&2
  echo "Set PASHIPPERCODE_GITHUB_TOKEN for that account." >&2
  exit 1
fi

if ! gh repo view "${FORK_REPO}" >/dev/null 2>&1; then
  echo "Fork missing. Create: gh repo fork ${UPSTREAM} --clone=false" >&2
  exit 1
fi

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

AUTH_URL="https://x-access-token:${TOKEN:-}@github.com/${FORK_REPO}.git"
if [[ -z "${TOKEN}" ]]; then
  AUTH_URL="https://github.com/${FORK_REPO}.git"
fi

git clone "${AUTH_URL}" "${WORKDIR}/matchplane"
cd "${WORKDIR}/matchplane"
git fetch origin main "${FEATURE_BRANCH}" 2>/dev/null || true
git checkout -B "${FEATURE_BRANCH}" "origin/${FEATURE_BRANCH}" 2>/dev/null || git checkout -B "${FEATURE_BRANCH}"

if [[ -f "${SCRIPT_DIR}/matchplane-challenge-11.bundle" ]]; then
  git pull --ff-only "${SCRIPT_DIR}/matchplane-challenge-11.bundle" "${FEATURE_BRANCH}" \
    || git pull "${SCRIPT_DIR}/matchplane-challenge-11.bundle" "${FEATURE_BRANCH}"
elif compgen -G "${SCRIPT_DIR}/patches/"'*.patch' >/dev/null; then
  git am "${SCRIPT_DIR}"/patches/*.patch || true
fi

git push -u origin "${FEATURE_BRANCH}"

# Merge feature into fork main (no FF-only so we always land challenge work)
git fetch origin main
git checkout -B main origin/main
if git merge --no-edit "${FEATURE_BRANCH}"; then
  :
else
  echo "merge conflict on main — aborting; resolve manually" >&2
  git merge --abort || true
  exit 1
fi
git push origin main

PR_TITLE='挑战11：首页改成「帮我找」、卡片抄了瓜子的作业、后台能配微信和短信登录了'
PR_BODY_FILE="${SCRIPT_DIR}/pr-body.md"
COMPARE="https://github.com/${UPSTREAM}/compare/main...${FORK_USER}:matchplane:main"

# Prefer updating existing PR from this head; else create
EXISTING="$(gh pr list --repo "${UPSTREAM}" --head "${FORK_USER}:main" --state open --json number -q '.[0].number' 2>/dev/null || true)"
if [[ -n "${EXISTING}" ]]; then
  echo "Open PR already uses ${FORK_USER}:main → #${EXISTING}"
  if [[ -f "${PR_BODY_FILE}" ]]; then
    gh pr edit "${EXISTING}" --repo "${UPSTREAM}" --title "${PR_TITLE}" --body-file "${PR_BODY_FILE}" || true
  fi
else
  # Close stale feature-branch PR if present (duplicate of main head)
  OLD="$(gh pr list --repo "${UPSTREAM}" --head "${FORK_USER}:${FEATURE_BRANCH}" --state open --json number -q '.[0].number' 2>/dev/null || true)"
  if [[ -n "${OLD}" ]]; then
    gh pr close "${OLD}" --repo "${UPSTREAM}" --comment "Superseded by ${FORK_USER}:main → ${UPSTREAM}:main" || true
  fi
  if [[ -f "${PR_BODY_FILE}" ]]; then
    gh pr create \
      --repo "${UPSTREAM}" \
      --base main \
      --head "${FORK_USER}:main" \
      --title "${PR_TITLE}" \
      --body-file "${PR_BODY_FILE}" || echo "Create failed; open ${COMPARE}"
  fi
fi

echo ""
echo "Done. Compare: ${COMPARE}"
