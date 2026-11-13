#!/bin/bash
# braille_bar.sh VALUE MAX [WIDTH]  ->  [⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀]
# Whole cells only (same look as the eww panel); default 10 cells = 10% each.
value=${1:-0}
max=${2:-100}
width=${3:-10}

filled=$(( (value * width * 2 + max) / (max * 2) ))   # rounded
(( filled > width )) && filled=$width
(( filled < 0 )) && filled=0

bar=""
for ((i = 0; i < width; i++)); do
	(( i < filled )) && bar+="⣿" || bar+="⠀"
done
echo "[$bar]"
