@_default:
  pixi run just --list --unsorted

# Run all build-related recipes in the justfile
run-all: update-quarto-theme check-all format-md test-all build-all

# Run all check-related recipes
check-all: check-spelling check-urls

# Run all test-related recipes
test-all: (test "true" "netlify") (test "true" "gh-pages") (test "false" "netlify") (test "false" "gh-pages")

# Run all build-related recipes
build-all: build-citation build-contributors build-website build-readme

# List all TODO items in the repository
list-todos:
  # `-G` is a negation.
  pixi run rg \
    --hidden \
    -G ".git/*" \
    -G "justfile" \
    -G "template/*" \
    -G "CHANGELOG.md" \
    -G "copier.yaml" \
    TODO

# Install or update the prek pre-commit hooks
install-precommit:
  pixi run prek install
  pixi run prek run --all-files
  pixi run prek update

# Update (or add if not present) the Quarto seedcase-theme extension
update-quarto-theme:
  pixi run quarto update seedcase-project/seedcase-theme --no-prompt

# Check for spelling errors in files
check-spelling:
  pixi run typos --config .config/typos.toml

# Check that URLs work
check-urls:
  pixi run lychee . --config .config/lychee.toml

# Format Markdown files
format-md:
  # Use both rumdl and panache, for different purposes
  pixi run rumdl fmt --silent
  pixi run panache format . --quiet

# Test template creation with specific parameters: `for_seedcase` and `hosting_provider`
test for_seedcase="true" hosting_provider="netlify":
  sh ./test-template.sh {{ for_seedcase }} {{ hosting_provider }}

# Test template creation through use of the question approach
test-manual:
  mkdir -p _temp/manual
  rm -rf _temp/manual/test-template
  pixi run copier copy -r HEAD . _temp/manual/test-template

# Clean up any leftover and temporary build files
cleanup:
  rm -rf _temp

# Re-build the README file from the Quarto version
build-readme:
  pixi run quarto render README.qmd --to gfm

# Generate a Quarto include file with the contributors
build-contributors:
  sh ./tools/get-contributors.sh seedcase-project/t-squared > docs/includes/_contributors.qmd

# Generate the citation files
build-citation:
  pixi run cffconvert --validate
  pixi run cffconvert --format apalike --outfile docs/includes/_apa-citation.qmd
  pixi run cffconvert --format bibtex --outfile docs/includes/_bibtex-citation.qmd

# Build the website using Quarto
build-website:
  pixi run quarto render

# Preview the website with automatic reload on changes
preview-website:
  pixi run quarto preview

# Check for and apply updates from the template
update-from-template:
  pixi run copier update --defaults

# Reset repo changes to match the template
reset-from-template:
  pixi run copier recopy --defaults
