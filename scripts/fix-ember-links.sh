#!/bin/sh
# Works around embr 1.1.0 not rewriting instance requires in the submodules of
# Wally packages. They expect Wally's layout, with each dependency next to `src`:
#     local Packages = script.Parent.Parent
#     require(Packages.ES7Types)
# embr puts the links in `<package>/packages/roblox/` instead, so this copies
# each link next to `src` and lists it in the package's Rojo project file.
# Runs as `postinstall`, and is safe to run repeatedly.
set -eu
cd "$(dirname "$0")/../packages/roblox/.ember"

for link in */packages/roblox/*.luau; do
	[ -e "$link" ] || continue
	package=${link%%/*}
	file=${link##*/}
	name=${file%.luau}
	project=$package/default.project.json

	# The copy is two folders higher up, so its path needs two fewer `../`.
	sed 's|require("\.\./\.\./\.\./|require("../|' "$link" > "$package/$file"

	if ! grep -qF "\"\$path\": \"$file\"" "$project"; then
		sed "s|^    \"\\\$className\": \"Folder\",|&\\
    \"$name\": { \"\$path\": \"$file\" },|" "$project" > "$project.tmp"
		mv "$project.tmp" "$project"
	fi
	grep -qF "\"\$path\": \"$file\"" "$project" || {
		echo "fix-ember-links: could not add $name to $project" >&2
		exit 1
	}
done
