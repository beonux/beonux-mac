.PHONY: check full pictures

# Every test, and every line of the core reached by one.
check:
	@python3 scripts/check_names.py
	@python3 -I scripts/check_links.py
	@python3 -I scripts/check_versions.py
	@bash scripts/coverage.sh

# The same tests with every part in its real size. Before a release: it writes and reads back 4 GB.
full:
	@BEONUX_FULL=1 swift test

# Every screen as a picture, to look at after a change.
pictures:
	@swift run pictures build/pictures
