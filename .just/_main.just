# .just/_main.just

# Common recipes.
import 'git.just'
import 'github.just'
import 'utils.just'

# Language recipes.

# Project recipes.
import 'ci.just'

# Setup this project (tooling, hooks)
[group('_')]
setup:
	just no_index

	just install_cargo_tools zizmor

# Bump all dependencies
[group('_')]
bump:
	just update_images
	just update_actions
	just audit_actions
	just lint_just
	just update_readme
	just check_markdown
	just check_typos

# Set the README examples to the latest tag
[group('_')]
[no-exit-message]
[script]
update_readme:
	echo {{ title(['Set the README examples to the latest', BOLD + 'tag']) }}

	# Use pushed tags only.
	tag="$(git ls-remote --tags --refs origin 'v*' | sed 's|.*refs/tags/||' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1 || true)";
	if [ -z "$tag" ]; then
		echo {{ error('No remote tag found') }};
		exit 1;
	fi

	updated="$(sed -E "s|(ystorian/workflows/\.github/workflows/[A-Za-z0-9_-]+\.yaml)@[^ ]+( # [^ ]+)?|\1@$tag|" README.md)";
	printf '%s\n' "$updated" > README.md;

	echo {{ info(['README examples set to', GREEN + BOLD + '$tag']) }}
	echo {{ done('') }}
