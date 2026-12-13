# make test: our own plugins' specs, then every glyph against the font.
.PHONY: test
test:
	nvim --headless -u NONE -i NONE -l tests/run.lua
	nvim --headless -u NONE -i NONE -l tests/glyphs.lua
