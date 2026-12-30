# Renders every picture. Pass "room" to leave the dream as it is.
cd "$(dirname "$0")"; B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"; R="$(cygpath -m "$PWD")/renders"
say() { grep -E "Traceback|Error|line [0-9]"; }
if [ "$1" != room ]; then
	for n in dream travel; do "$B" -b -P blender/dream.py -- $R/${n}_raw.png 704 528 128 2>&1 | say & done; wait
fi
for s in on off; do "$B" -b -P blender/room.py -- $s $R/${s}_raw.png 1024 896 160 $R/dream_raw.png 2>&1 | say & done; wait
