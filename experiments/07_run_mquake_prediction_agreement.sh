#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# Same checkpoints, candidate budget, cap and execution seed as Table 2.
# Optional checkpoint seed arguments permit running a subset (e.g. 42).
seeds=(0 42 100)
if [[ $# -gt 0 ]]; then seeds=("$@"); fi
manifest="experiment_logs/07_mquake_prediction_agreement_predictions_manifest.tsv"
mkdir -p experiment_logs
for seed in "${seeds[@]}"; do
  case "$seed" in 0|42|100) ;; *) echo "Invalid checkpoint seed: $seed" >&2; exit 2 ;; esac
  for config in configs/mquake_st_single.yaml configs/mquake_st_multi.yaml; do
    bash scripts/run_paper_eval.sh 07_mquake_prediction_agreement "$config" "$seed" 42 100 true "$manifest" \
      --rate_max_num_actions_override 200 --rate_print_predictions true
  done
done
echo "Prediction files are under each manifest output_dir/predictions/."
echo "Manifest: $manifest"
