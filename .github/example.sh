# Builds the editor and types in it on a pseudo-terminal.
set -euo pipefail
blood build edit.main -o "$PWD/edit"
python3 .github/drive.py "$PWD/edit"
