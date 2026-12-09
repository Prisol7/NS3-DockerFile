#!/usr/bin/env bash
# Entry point for the ns-3 container.
#   ns3-entry run <name> [args...]   build /sims/<name>.cc and run it; output files land in /sims
#   ns3-entry example <name> [args]  run a built-in ns-3 example (e.g. hello-simulator, first)
#   ns3-entry test                   run the ns-3 test suite
#   ns3-entry shell                  interactive bash inside /ns3
#   ns3-entry <anything else>        passed straight to ./ns3
set -e
cd /ns3

#copy any user .cc files into ns-3's scratch folder so they get compiled
shopt -s nullglob
for f in /sims/*.cc; do
    cp "$f" scratch/
done

case "$1" in
    run)
        shift
        name="${1%.cc}"; shift || true
        if [ -z "$name" ]; then
            echo "Usage: run <name> [program args]"; exit 1
        fi
        #--cwd makes traces/pcap/output files appear in your mounted folder
        exec ./ns3 run --cwd=/sims "scratch/$name $*"
        ;;
    example)
        shift
        name="$1"; shift || true
        exec ./ns3 run --cwd=/sims "$name $*"
        ;;
    test)
        exec ./test.py
        ;;
    shell|"")
        exec bash
        ;;
    *)
        exec ./ns3 "$@"
        ;;
esac
