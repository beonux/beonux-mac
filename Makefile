.PHONY: check pictures

# Every test, and every line of the core reached by one.
check:
	@python3 scripts/check_names.py
	@bash scripts/coverage.sh

# Every screen as a picture, to look at after a change.
pictures:
	@swift run pictures build/pictures
