#!/bin/bash
# Template for batch-ingesting a source split into chapter/section files.
# Copy this to raw/<your-source-dir>/ingest.sh and customize.
set -e

WORKSPACE="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCE_DIR="raw/textbooks/your-source-here"

# Pin the model for consistent results.
MODEL="claude-sonnet-4-6"

# --- Reset the wiki (optional — uncomment to start fresh) ---
# echo "=== Resetting wiki ==="
# rm -f "$WORKSPACE"/wiki/sources/*.md
# rm -f "$WORKSPACE"/wiki/entities/*.md
# rm -f "$WORKSPACE"/wiki/concepts/*.md
# rm -f "$WORKSPACE"/wiki/comparisons/*.md
# cat > "$WORKSPACE/wiki/index.md" << 'EOF'
# # Index
#
# ## Entities
#
# _No entity pages yet._
#
# ## Concepts
#
# _No concept pages yet._
#
# ## Sources
#
# _No sources ingested yet._
#
# ## Comparisons
#
# _No comparison pages yet._
# EOF
# cat > "$WORKSPACE/wiki/log.md" << 'EOF'
# # Log
# EOF
# echo "Wiki reset complete."

# --- Ingest each chunk ---
# List your chapter/section files here.
CHUNKS=(
  "ch01-example.md"
  "ch02-example.md"
)

for chunk in "${CHUNKS[@]}"; do
  echo "=== Ingesting $chunk ==="
  cd "$WORKSPACE"
  claude \
    --print \
    --permission-mode acceptEdits \
    --model "$MODEL" \
    "ingest ${SOURCE_DIR}/${chunk}"
  echo ""
  echo "=== Done with $chunk ==="
  echo ""
done

echo "All chunks ingested."
