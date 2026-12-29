#!/usr/bin/env bash
# Download the pinned fonts and write fonts/VERSIONS and fonts/SHA256SUMS. Run: just generate --fonts
#
# Use the upstream releases. A CDN subset removes the `smcp`, `c2sc`, `onum`, and
# `MATH` tables. STIX Two has `.woff2` files. Commit Mono has only `.otf` files, so the
# recipe converts them with `woff2_compress` if that program is available, or with
# fontTools (`pip install fonttools brotli`).
set -euo pipefail
cd "$(dirname "$0")/.."

stix="v2.13b171"
commit_mono="1.143"
font_dir="fonts"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT
mkdir -p "${font_dir}"

echo "==> STIX Two ${stix} (stipub/stixfonts)"
stix_base="https://raw.githubusercontent.com/stipub/stixfonts/${stix}"
for f in \
    STIXTwoText-Regular.woff2 \
    STIXTwoText-Italic.woff2 \
    STIXTwoText-SemiBold.woff2 \
    STIXTwoText-SemiBoldItalic.woff2 \
    STIXTwoText-Bold.woff2 \
    STIXTwoText-BoldItalic.woff2 \
    STIXTwoMath-Regular.woff2
do
    curl -fsSL "${stix_base}/fonts/static_otf_woff2/${f}" -o "${font_dir}/${f}"
done
curl -fsSL "${stix_base}/OFL.txt" -o "${font_dir}/OFL-STIXTwo.txt"

echo "==> Commit Mono v${commit_mono} (eigilnikolajsen/commit-mono)"
curl -fsSL \
    "https://github.com/eigilnikolajsen/commit-mono/releases/download/v${commit_mono}/CommitMono-${commit_mono}.zip" \
    -o "${tmp_dir}/cm.zip"
unzip -j -q "${tmp_dir}/cm.zip" "*/CommitMono-*.otf" "*/license.txt" -d "${tmp_dir}/cm"
cp "${tmp_dir}/cm/license.txt" "${font_dir}/OFL-CommitMono.txt"

if command -v woff2_compress >/dev/null 2>&1; then
    for otf in "${tmp_dir}"/cm/CommitMono-*.otf; do
        woff2_compress "${otf}" >/dev/null
        mv "${otf%.otf}.woff2" "${font_dir}/"
    done
else
    python3 - "${tmp_dir}/cm" "${font_dir}" <<'PY'
import glob, os, sys
from fontTools.ttLib import TTFont

src_dir, dst_dir = sys.argv[1], sys.argv[2]
for otf in sorted(glob.glob(os.path.join(src_dir, "CommitMono-*.otf"))):
    ft = TTFont(otf)
    ft.flavor = "woff2"
    ft.save(os.path.join(dst_dir, os.path.basename(otf)[:-4] + ".woff2"))
PY
fi

# Stop if a download is a subset. These tables are the reason to host the fonts here
# and not get them from Google Fonts.
if python3 -c "import fontTools, brotli" >/dev/null 2>&1; then
    python3 - "${font_dir}" <<'PY'
import glob, os, sys
from fontTools.ttLib import TTFont

fdir = sys.argv[1]
for p in sorted(glob.glob(os.path.join(fdir, "STIXTwoText-*.woff2"))):
    feats = {r.FeatureTag for r in TTFont(p)["GSUB"].table.FeatureList.FeatureRecord}
    assert {"smcp", "c2sc", "onum"} <= feats, f"{p} missing smcp/c2sc/onum: {feats}"
assert "MATH" in TTFont(os.path.join(fdir, "STIXTwoMath-Regular.woff2")), "no MATH table"
for p in sorted(glob.glob(os.path.join(fdir, "CommitMono-*.woff2"))):
    ft = TTFont(p)
    feats = {r.FeatureTag for r in ft["GSUB"].table.FeatureList.FeatureRecord}
    assert "calt" in feats and len(ft.getGlyphOrder()) >= 1900, f"{p} appears subsetted"
print("verified OpenType tables (STIX Two smcp/c2sc/onum + MATH) and full Commit Mono")
PY
fi

cat > "${font_dir}/VERSIONS" <<EOF
STIX_VERSION=${stix}
COMMIT_MONO_VERSION=${commit_mono}
EOF

( cd "${font_dir}" && LC_ALL=C sha256sum *.woff2 > SHA256SUMS && sha256sum -c SHA256SUMS >/dev/null )
echo "==> wrote ${font_dir}/VERSIONS and ${font_dir}/SHA256SUMS"
