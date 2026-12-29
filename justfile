# The commands for this repository.

name := `sed -n 's/^name = "\(.*\)"/\1/p' typst.toml`
version := `sed -n 's/^version = "\(.*\)"/\1/p' typst.toml`

# The files of the package. `just package` copies them, Typst Universe gets them.
files := "typst.toml LICENSE README.md thumbnail.png src template examples docs/api.md docs/styling.md docs/manual.pdf assets/preview-light.png assets/preview-dark.png"

# List the recipes
default:
    @just --list

# Format every file (treefmt.toml). `just fmt --check` only reports.
fmt *flags:
    treefmt {{ if flags == "--check" { "--ci" } else { flags } }}

# Find spelling errors (typos) and Python lint errors (ruff)
lint:
    typos
    ruff check .

# Compile the tests, the examples and the README examples. Writes no files in the repository.
test:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp="$(mktemp -d)"
    trap 'rm -rf "${tmp}"' EXIT
    trap 'exit 130' INT TERM
    pkg="${tmp}/pkg"
    out="${tmp}/out"
    mkdir -p "${out}" "${tmp}/readme"
    just package "${pkg}" >/dev/null

    # Every @preview/{{ name }} import names the version in typst.toml.
    wrong="$(grep -rn --include='*.typ' --include='*.md' "@preview/{{ name }}:[0-9]" README.md src template examples tests docs assets \
        | grep -v "@preview/{{ name }}:{{ version }}" || true)"
    if [ -n "${wrong}" ]; then
        echo "::error::these imports do not name @preview/{{ name }}:{{ version }}:"
        echo "${wrong}"
        exit 1
    fi

    # 1. Compile the template and the examples as HTML bundles.
    for site_dir in template examples/portfolio examples/blog; do
        typst compile --package-path "${pkg}" --features html,bundle --format bundle "${site_dir}/site.typ" "${out}/$(echo "${site_dir}" | tr '/' '_')"
    done

    # Every option the sites above leave at its default, asserted one by one.
    typst compile --package-path "${pkg}" --features html,bundle --format bundle tests/options/site.typ "${tmp}/options"
    python3 tests/options.py "${tmp}/options"
    # A preset and a core site on the public names alone.
    typst compile --package-path "${pkg}" --features html,bundle --format bundle tests/preset/site.typ "${tmp}/preset"
    python3 tests/preset.py "${tmp}/preset"
    # A misspelled option is an error, in the core and in the preset.
    for bad in 'site.with(titel: "x")' 'blog.site.with(titel: "x")' 'blog.site.with(theme: (papper: red))' \
        'site.with(slots: (header: 1))' 'site.with(labels: (autor: "x"))' 'site.with(collections: (a: (path: "x")))' \
        'blog.site\n#blog.post(blog.post(title: "x", collection: "nope")[x]) <x>'; do
        printf '#import "@preview/{{ name }}:%s": *\n#show: %b\n= Bad\n' "{{ version }}" "${bad}" > "${tmp}/bad.typ"
        if typst compile --package-path "${pkg}" --features html,bundle --format bundle "${tmp}/bad.typ" "${tmp}/bad" 2>/dev/null; then
            echo "::error::${bad} compiled; a misspelled option must fail"
            exit 1
        fi
    done

    # 2. Compile the unit tests, standalone HTML and paged PDF.
    #
    # The template is compiled paged as well, so nothing can break the target that
    # `typst compile` uses by default. The Universe checker enables no in-development
    # features, so `html` does not exist there in a paged compile: the package check in
    # release.yaml covers that.
    typst compile --root . --package-path "${pkg}" tests/unit.typ "${out}/unit.pdf"
    # A site with a theme of its own needs the most layout passes, and Typst has five. The
    # Universe checker counts the warning as a failure.
    for paged in template tests/options tests/preset; do
        typst compile --package-path "${pkg}" "${paged}/site.typ" "${tmp}/paged.pdf" 2>"${tmp}/paged.log" || { cat "${tmp}/paged.log"; exit 1; }
        if grep -q "did not converge" "${tmp}/paged.log"; then
            cat "${tmp}/paged.log"
            echo "::error::${paged}/site.typ does not converge in paged output"
            exit 1
        fi
    done
    typst compile --root . --package-path "${pkg}" --features html --format html tests/unit.typ "${out}/unit.html"
    typst compile --package-path "${pkg}" --features html --format html template/posts/fixed-points.typ "${tmp}/fixed-points.html"
    typst compile --package-path "${pkg}" template/posts/fixed-points.typ "${tmp}/fixed-points.pdf"
    typst compile --package-path "${pkg}" template/posts/minimal-bundles.typ "${tmp}/minimal-bundles.pdf"

    # 3. The README examples that import the package. Blocks tagged `no-run` or `ignore` are skipped.
    awk -v dir="${tmp}/readme" '
        /^```(typ|typst)([ \t]|$)/ { if ($0 !~ /no-run|ignore/) { n++; file = dir "/" n ".typ"; inside = 1 }; next }
        inside && /^```/ { inside = 0; close(file); next }
        inside { print > file }
    ' README.md
    for f in "${tmp}"/readme/*.typ; do
        [ -e "${f}" ] || continue
        grep -q "@preview/{{ name }}:{{ version }}" "${f}" || continue
        typst compile --package-path "${pkg}" --features html,bundle --format bundle "${f}" "${f%.typ}"
    done

    # 4. Validate sitemap.xml, robots.txt, RSS/Atom XML, .typ sources, tags, backlinks, a11y, and internal href targets.
    python3 - "${out}" <<'PY'
    import pathlib, re, sys, xml.etree.ElementTree as ET

    def fail(msg):
        # GitHub Actions turns `::error::` into a job annotation with the message attached.
        print(f"::error::{msg}")
        raise SystemExit(1)

    base = pathlib.Path(sys.argv[1])
    unit_html = (base / "unit.html").read_text()

    # Native `html.*` constructors are Typst's own, so the test asserts that `thyme` does
    # not interfere with them: an attribute value stays the string it was given, an empty
    # element keeps its open/close pair, and nesting is preserved.
    if '<button disabled="false" data-ok="true">' not in unit_html:
        fail("attribute rendering failed")
    if '<div class="empty-box"></div>' not in unit_html:
        fail("empty native element lost its self-closing form")
    if not re.search(r"<li>first</li>\s*<li>second — … …</li>", unit_html):
        m = re.search(r"<li>first.{0,140}", unit_html, re.S)
        fail(f"native element nesting failed; got {m.group(0)!r}" if m else "native element nesting failed")
    # The exporter writes a real newline inside `<pre>`, so the literal is built rather
    # than written: a real newline would break this Python block across two lines.
    pre_literal = "<pre><code>line 1" + chr(10) + "  indented line 2</code></pre>"
    if pre_literal not in unit_html:
        fail("<pre> whitespace preservation failed")
    if '<mo form="prefix" stretchy="false">(</mo><mi>𝑒</mi><mo stretchy="false">)</mo>' not in unit_html:
        fail("with-html-math failed to suppress auto-lr stretch on F(e)")
    if '<msup><mi>𝑑</mi><mi>∗</mi></msup>' not in unit_html or '<msup><mi>ℝ</mi><mi>+</mi></msup>' not in unit_html:
        fail("with-html-math failed to normalize lone script operators")
    if '<mrow><mo>(</mo><mfrac><mi>𝑎</mi><mi>𝑏</mi></mfrac><mo>)</mo></mrow>' not in unit_html:
        fail("with-html-math broke stretchy frac delimiters")
    if '<mrow><mo>(</mo><mi>𝑒</mi><mo>)</mo></mrow>' not in unit_html:
        fail("with-html-math broke explicit lr((e))")
    if "font-variant-caps: small-caps" not in unit_html or "font-variant-caps: all-small-caps" not in unit_html:
        fail("smallcaps HTML export failed")

    for bundle in sorted(p for p in base.iterdir() if p.is_dir()):
        try:
            ET.fromstring((bundle / "sitemap.xml").read_text())
        except Exception as e:
            fail(f"invalid {bundle}/sitemap.xml: {e}")
        # `robots` and `llms` are pass-through files: the bundle carries exactly the bytes
        # the author pointed at, or no file at all. Assert that, because it is the contract
        # that replaced generating them.
        # Only the blog example opts in, by pointing at `examples/blog/*.txt`. The bundle
        # directory is named after the site path with `/` replaced, so match that rather
        # than the bare name. Compare against the repository file, not against the bundle
        # itself, or the check passes no matter what the recipe does.
        opts_in = bundle.name == "examples_blog"
        for name in ("robots.txt", "llms.txt"):
            got = bundle / name
            if opts_in:
                source = pathlib.Path.cwd() / "examples" / "blog" / name
                if not got.is_file():
                    fail(f"missing {bundle}/{name}")
                if got.read_bytes() != source.read_bytes():
                    fail(f"{bundle}/{name} is not a byte-for-byte copy of {source}")
            elif got.exists():
                fail(f"{bundle}/{name} exists but the site did not pass `path(...)`")
        # The Tadi source for the home page is `site.typ` (`source-path-for("index.html")`),
        # not `index.typ`. Assert the documented mapping rather than a literal name.
        if not (bundle / "site.typ").is_file():
            fail(f"missing Tadi site.typ in {bundle}")
        if "<script" in (bundle / "index.html").read_text():
            fail(f"unexpected <script> on codeless {bundle}/index.html")
        if (bundle / "atom.xml").exists():
            try:
                ET.fromstring((bundle / "atom.xml").read_text())
            except Exception as e:
                fail(f"invalid {bundle}/atom.xml: {e}")
        if (bundle / "rss.xml").exists():
            rss_txt = (bundle / "rss.xml").read_text()
            try:
                ET.fromstring(rss_txt)
            except Exception as e:
                fail(f"invalid {bundle}/rss.xml: {e}")
            if "<lastBuildDate>" not in rss_txt:
                fail(f"missing <lastBuildDate> in {bundle}/rss.xml")
        for html_file in sorted(bundle.rglob("*.html")):
            txt = html_file.read_text()
            if ">??" in txt or "[??]" in txt:
                fail(f"unresolved ref in {html_file}")
            for href in re.findall(r'href="([^"#?]+)', txt):
                if href.startswith(("http://", "https://", "mailto:", "javascript:", "data:")):
                    continue
                target = (html_file.parent / href.lstrip("/")) if not href.startswith("/") else (bundle / href.lstrip("/"))
                if not target.resolve().exists():
                    fail(f"broken href={href!r} in {html_file}")

    blog_b = base / "examples_blog"
    if not ((blog_b / "about/index.html").is_file() and (blog_b / "about.typ").is_file()):
        fail("mounted webpage about/ missing html or .typ source")
    if not ((blog_b / "tags/index.html").is_file() and (blog_b / "tags/algebra/index.html").is_file()):
        fail("static tags/ archive pages missing")
    tags_idx = (blog_b / "tags/index.html").read_text()
    if 'algebra/index.html">#algebra</a>' not in tags_idx:
        fail("tag-cloud failed to emit live <a> links")
    sm_html = (blog_b / "posts/state-machine/index.html").read_text()
    bi_html = (blog_b / "posts/bilingual-notes/index.html").read_text()
    if '<footer class="blog-backlinks">' not in sm_html:
        fail("missing blog-backlinks footer")
    if '<nav class="blog-post-nav"' not in sm_html:
        fail("missing post-nav")
    if '<time datetime="' not in sm_html:
        fail("missing semantic <time datetime>")
    # a ```mermaid block renders to a .blog-diagram figure (inline svg), not a code block
    if sm_html.count('<figure class="blog-diagram"') < 2 or 'stateDiagram-v2' in sm_html:
        fail("mermaid block did not render as a blog-diagram figure")
    if '<div class="blog-sbox"' not in bi_html or '<aside class="blog-sbox"' in bi_html:
        fail("blog-sbox must be a Reader-Mode-safe <div>, not <aside>")
    if 'aria-label="Language: en"' not in bi_html or 'aria-label="Toggle sidenote 1"' not in sm_html:
        fail("missing a11y labels on language switcher / sidenote toggle")
    if '<nav class="blog-toc"' not in bi_html:
        fail("missing blog-toc")
    if "citation_technical_report_number" not in bi_html:
        fail("missing Scholar citation meta")
    if '<content type="html">' not in (blog_b / "atom.xml").read_text():
        fail("atom.xml missing full-HTML <content>")
    if "<content:encoded>" not in (blog_b / "rss.xml").read_text():
        fail("rss.xml missing <content:encoded>")

    print("verified unit tests, sitemap.xml, robots.txt, full-HTML feeds, live tag-cloud links, Reader-Mode divs, a11y controls, .typ sources, and internal hrefs across all 3 bundles")
    PY

    echo "test: all tests passed"

# Everything CI runs: format check, lint, tests, manual. Writes no files in the repository.
check: (fmt "--check") lint test
    #!/usr/bin/env bash
    set -euo pipefail
    tmp="$(mktemp -d)"
    trap 'rm -rf "${tmp}"' EXIT
    trap 'exit 130' INT TERM
    just package "${tmp}/pkg" >/dev/null
    typst compile --root . --package-path "${tmp}/pkg" docs/manual.typ "${tmp}/manual.pdf"
    typst compile --package-path "${tmp}/pkg" --format png --ppi 250 assets/thumbnail.typ "${tmp}/thumbnail.png"

# Build the files that the repository keeps: docs/manual.pdf and thumbnail.png
doc:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp="$(mktemp -d)"
    trap 'rm -rf "${tmp}"' EXIT
    trap 'exit 130' INT TERM
    just package "${tmp}" >/dev/null
    # SOURCE_DATE_EPOCH fixes the creation date, so the PDF is reproducible.
    SOURCE_DATE_EPOCH=0 typst compile --root . --package-path "${tmp}" docs/manual.typ docs/manual.pdf
    # A miniature post of the `blog` preset on one page. Without `--pages`, a second page
    # makes typst refuse the output name, so the recipe fails.
    typst compile --package-path "${tmp}" --format png --ppi 250 assets/thumbnail.typ thumbnail.png

# Copy the package files into <out>/<namespace>/<name>/<version>
package out="dist" namespace="preview":
    #!/usr/bin/env sh
    set -eu
    dest="{{ out }}/{{ namespace }}/{{ name }}/{{ version }}"
    rm -rf "${dest}"
    mkdir -p "${dest}"
    tar -cf - {{ files }} | tar -xf - -C "${dest}"
    echo "package: ${dest}"

# Install the package as @local/<name>:<version>
install: (package data_directory() / "typst" / "packages" "local")

# Remove the package from @local
uninstall:
    rm -rf "{{ data_directory() / "typst" / "packages" / "local" / name / version }}"

# Remove the files that the recipes make
clean:
    rm -rf dist

# Write a new version into typst.toml, the imports, the links and CHANGELOG.md
bump new:
    #!/usr/bin/env sh
    set -eu
    old="{{ version }}"
    new="{{ new }}"
    printf '%s' "${new}" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' \
        || { echo "bump: version '${new}' is not X.Y.Z" >&2; exit 1; }
    [ -z "$(git status --porcelain)" ] || { echo "bump: working tree is not clean; commit first" >&2; exit 1; }
    # Imports (@preview/<name>:<version>) and links to a tag (/v<version>/).
    git grep -lF -e "@preview/{{ name }}:${old}" -e "/v${old}/" -- ':!CHANGELOG.md' | while read -r f; do
        sed -i.bak -e "s|@preview/{{ name }}:${old}|@preview/{{ name }}:${new}|g" -e "s|/v${old}/|/v${new}/|g" "${f}"
        rm "${f}.bak"
    done
    sed -i.bak "s/^version = \"${old}\"/version = \"${new}\"/" typst.toml
    rm typst.toml.bak
    awk -v new="${new}" -v date="$(date +%Y-%m-%d)" \
        '{ print } /^## \[Unreleased\]$/ { print ""; print "## [" new "] - " date }' CHANGELOG.md > CHANGELOG.md.new
    mv CHANGELOG.md.new CHANGELOG.md
    echo "bump: ${old} -> ${new}. Move the notes below '## [${new}]' in CHANGELOG.md, run just doc, then commit."

# Print the notes of a version from CHANGELOG.md
notes version=version:
    @awk -v v="{{ version }}" '/^## \[/ { if (found) exit; found = (index($0, "## [" v "]") == 1); next } found' CHANGELOG.md

# Tag v<version> and push the tag. `--check` validates only. CI then checks the package and publishes the GitHub Release.
release *flags:
    #!/usr/bin/env sh
    set -eu
    version="{{ version }}"
    tag="v${version}"
    case "{{ flags }}" in
        "" | --check) ;;
        *) echo "release: unknown flag '{{ flags }}' (known: --check)" >&2; exit 1 ;;
    esac
    ! git rev-parse -q --verify "refs/tags/${tag}" >/dev/null \
        || { echo "release: tag ${tag} exists; run just bump" >&2; exit 1; }
    grep -Eq "^## \[${version}\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$" CHANGELOG.md \
        || { echo "release: CHANGELOG.md has no '## [${version}] - YYYY-MM-DD' section; run just bump" >&2; exit 1; }
    [ -n "$(just notes | tr -d '[:space:]')" ] \
        || { echo "release: the CHANGELOG.md section of ${version} is empty" >&2; exit 1; }
    [ -z "$(git status --porcelain)" ] || { echo "release: working tree is not clean; commit first" >&2; exit 1; }
    git fetch -q origin
    [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}')" ] \
        || { echo "release: HEAD differs from upstream; push or pull first" >&2; exit 1; }
    just check
    if [ "{{ flags }}" = --check ]; then
        echo "release: ${tag} is ready"
        exit 0
    fi
    git tag -a "${tag}" -m "{{ name }} ${version}"
    git push origin "${tag}"
    echo "release: pushed ${tag}. CI checks the package and publishes the GitHub Release. Then run just submit."

# Push the package of the GitHub Release v<version> to a fork of typst/packages. Open the pull request by hand.
submit fork="bfeitknecht/packages":
    #!/usr/bin/env bash
    set -euo pipefail
    name="{{ name }}"
    version="{{ version }}"
    fork="{{ fork }}"
    branch="${name}-${version}"
    tmp="$(mktemp -d)"
    trap 'rm -rf "${tmp}"' EXIT
    # The archive that CI checked with the package check of typst/packages.
    gh release download "v${version}" --pattern "${name}-${version}.tar.gz" --dir "${tmp}"
    # Start at the last typst/packages commit that the fork has: the pull request then
    # holds only this package, and the fork needs no sync.
    base="$(gh api "repos/typst/packages/compare/main...${fork%%/*}:${fork#*/}:main" --jq .merge_base_commit.sha)"
    git init -q "${tmp}/packages"
    cd "${tmp}/packages"
    git remote add fork "git@github.com:${fork}.git"
    git sparse-checkout set "packages/preview/${name}"
    git fetch -q --depth 1 --filter=blob:none fork "${base}"
    git switch -q -c "${branch}" FETCH_HEAD
    dest="packages/preview/${name}/${version}"
    rm -rf "${dest}"
    mkdir -p "${dest}"
    tar -xzf "${tmp}/${name}-${version}.tar.gz" -C "${dest}"
    git add "${dest}"
    git commit -q -m "${name}:${version}"
    git push -q --force fork "HEAD:refs/heads/${branch}"
    echo "submit: pushed ${branch} to ${fork}. Write the pull request text into a file, then run:"
    echo "  gh pr create --repo typst/packages --base main --head ${fork%%/*}:${branch} --title '${name}:${version}' --body-file <file>"

# ---- thyme only

# Serve a site with live reload on http://127.0.0.1:8080: template, examples/blog or examples/portfolio
[arg("port", long)]
serve site="template" port="8080":
    #!/usr/bin/env sh
    set -eu
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 130' INT TERM
    # A link to the repository: a change in src/ shows too.
    mkdir -p "$tmp/pkg/preview/{{ name }}"
    ln -s "$PWD" "$tmp/pkg/preview/{{ name }}/{{ version }}"
    typst watch --package-path "$tmp/pkg" --features html,bundle --format bundle --port {{ quote(port) }} {{ quote(site / "site.typ") }} "$tmp/site"
