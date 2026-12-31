.PHONY: check pages lint bench full pictures

export PYTHONDONTWRITEBYTECODE := 1

# Every test, and every line of the core reached by one.
check: pages lint
	@bash scripts/coverage.sh

# Everything that needs no Mac: the pages, the size of each function, and the scripts with their own tests.
pages:
	@python3 scripts/check-diagrams.py
	@python3 scripts/check-readme.py
	@python3 scripts/check-name.py
	@python3 scripts/check_names.py
	@python3 -I scripts/check_form.py
	@python3 -I scripts/check_links.py
	@python3 -I scripts/check_versions.py
	@python3 -I scripts/check_inventory.py
	@python3 -I scripts/check_swift.py
	@python3 -I scripts/check_complexity.py
	@bash -n scripts/release.sh scripts/coverage.sh scripts/bench.sh
	@python3 -m unittest discover -q -s checks

# The form of the Swift code, looked at with the formatter that comes with Swift.
lint:
	@swift format lint --strict -r Sources Tests Package.swift

# How fast a file is checked, written and read back, into a file and not onto a disk.
bench:
	@scripts/bench.sh

# The same tests with every part in its real size. Before a release: it writes and reads back 4 GB.
full:
	@BEONUX_FULL=1 swift test

# Every screen as a picture, to look at after a change.
pictures:
	@swift run pictures build/pictures
