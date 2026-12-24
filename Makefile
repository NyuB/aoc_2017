.PHONY: solve-2017-%-One
solve-2017-%-One:
	zig build run -- 2017 $* One

.PHONY: solve-2017-%-Two
solve-2017-%-Two:
	zig build run -- 2017 $* Two

.PHONY: daily-2017-%
daily-2017-%:
	zig build daily -- 2017 $*

.PHONY: test
test:
	zig build test