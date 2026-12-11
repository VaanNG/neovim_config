#!/bin/sh
# keys.sh 'text'  (printf-style escapes allowed, e.g. \x1b for Esc, \r for Enter)
kitty @ --to unix:/tmp/kt-review.sock send-text "$(printf "$1")"
