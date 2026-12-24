#!/usr/bin/env bash
set -euo pipefail
TOOLKIT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
source "$TOOLKIT_ROOT/lib/shared-functions.sh"
source "$TOOLKIT_ROOT/lib/config-seed/overleaf.rc"
version=$(head -n 1 "$TOOLKIT_ROOT/lib/config-seed/version")
unset OVERLEAF_IMAGE_NAME GIT_BRIDGE_IMAGE
test "$PROJECT_NAME" = cube-ayakaleaf
test "$SERVER_PRO" = true
for i in 1 2; do
  set_server_pro_image_name "$version"
  set_git_bridge_image_name "$version"
  [[ $IMAGE == ghcr.io/adm-cube-infra/cube-ayakaleaf:*@sha256:* ]]
  [[ $GIT_BRIDGE_IMAGE == ghcr.io/adm-cube-infra/cube-git-bridge:*@sha256:* ]]
  test "$(awk '{print $2}' "$TOOLKIT_ROOT/lib/images.lock" | sort -u | wc -l)" -eq 1
done
if (set_server_pro_image_name 0.0.0) 2>/dev/null; then exit 1; fi
OVERLEAF_IMAGE_NAME=local/leaf-standalone
GIT_BRIDGE_IMAGE=local/leaf-bridge
for i in 1 2; do
  set_server_pro_image_name "$version"
  set_git_bridge_image_name "$version"
  test "$IMAGE" = "local/leaf-standalone:$version"
  test "$GIT_BRIDGE_IMAGE" = "local/leaf-bridge:$version"
done
unset OVERLEAF_IMAGE_NAME
SERVER_PRO=false
set_server_pro_image_name "$version"
test "$IMAGE" = "sharelatex/sharelatex:$version"
