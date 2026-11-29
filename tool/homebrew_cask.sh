#!/usr/bin/env bash
# Writes the Homebrew cask of a release: what `brew install --cask` needs to
# fetch its disk image. CI commits it to the owner's tap once the release is
# published (.github/workflows/ci.yml); this script is the source, so the
# tap's copy is never edited by hand.
#
#   GITHUB_REPOSITORY=<owner>/<repo> tool/homebrew_cask.sh 1.2.0 vidctrl-1.2.0-macos.dmg
set -euo pipefail

version="$1"
dmg="$2"
repository="https://github.com/${GITHUB_REPOSITORY:?the repository whose releases hold the disk image}"
if command -v sha256sum > /dev/null; then
  checksum="$(sha256sum "$dmg")"
else
  checksum="$(shasum -a 256 "$dmg")"
fi
checksum="${checksum%% *}"

cat <<EOF
# Written by tool/homebrew_cask.sh in $repository;
# do not edit by hand.
cask "vidctrl" do
  version "$version"
  sha256 "$checksum"

  url "$repository/releases/download/v#{version}/vidctrl-#{version}-macos.dmg"
  name "VidCtrl"
  desc "Archive videos at a fraction of the size without losing quality"
  homepage "https://camctrl.app/vidctrl"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "VidCtrl.app"
  binary "#{appdir}/VidCtrl.app/Contents/MacOS/vidctrl-client"

  zap trash: "~/Library/Application Support/app.camctrl.vidctrl"
end
EOF
