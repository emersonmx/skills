# List available recipes
default:
    just --list

# Check required tools, set up Git hooks and install dependencies
setup:
    ./scripts/setup.sh

# Format Markdown, JSON and YAML files
format: (_prettier '--write')

# Check formatting of Markdown, JSON and YAML files
check: (_prettier '--check')

# Run the format script with the given mode (--check or --write)
_prettier MODE:
    ./scripts/format.sh {{MODE}}
