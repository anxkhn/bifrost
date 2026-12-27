#!/usr/bin/env bash
# Writes the text of a release. The workflow sets the variables.
set -euo pipefail
repo="https://github.com/$GITHUB_REPOSITORY"
cat <<M
Bifrost without the pages for paid features, ready to run. This is an unofficial fork.

> [!WARNING]
> It is built from Bifrost's \`dev\` branch ([${BASE:0:9}](https://github.com/maximhq/bifrost/commit/$BASE)), which is newer than Bifrost's last release and less tested. Make a backup of your database before you move from an official version.

### Download

| System | File |
|---|---|
| Linux, Intel or AMD | \`bifrost-community-v$VERSION-linux-amd64.tar.gz\` |
| Linux, ARM | \`bifrost-community-v$VERSION-linux-arm64.tar.gz\` |
| Mac, Apple silicon | \`bifrost-community-v$VERSION-macos-arm64.tar.gz\` |
| Mac, Intel | \`bifrost-community-v$VERSION-macos-amd64.tar.gz\` |
| Windows | \`bifrost-community-v$VERSION-windows-amd64.zip\` |

Or with Docker, for Intel, AMD and ARM:

\`\`\`bash
docker run -p 8080:8080 -e BIFROST_SETUP_TOKEN=choose-a-secret -v bifrost-data:/app/data $IMAGE:$VERSION
\`\`\`

### Where these files come from

GitHub built all of them from commit [${GITHUB_SHA:0:9}]($repo/commit/$GITHUB_SHA) in [this public run]($repo/actions/runs/$GITHUB_RUN_ID). The run first checks that no gateway file differs from Bifrost, and starts every file once before it is published. You can check a file yourself:

\`\`\`bash
gh attestation verify FILE --repo $GITHUB_REPOSITORY
gh attestation verify oci://$IMAGE@$DIGEST --repo $GITHUB_REPOSITORY
\`\`\`

The Mac and Windows files are not signed by Apple or Microsoft, so your system may ask before it opens them. On a Mac, run \`xattr -d com.apple.quarantine bifrost-http\` once.
M
