#!/bin/bash
MIN_FREE_GB=120

get_free_gb() {
  df -BG --output=avail "$NAMELIST_RUN" | tail -n 1 | tr -dc '0-9'
}

FREE_GB=$(get_free_gb)
echo "Available space: ${FREE_GB} GB (Minimum required: ${MIN_FREE_GB} GB)"

while [ "$FREE_GB" -lt "$MIN_FREE_GB" ]; do
  
  echo "Low disk space (${FREE_GB} GB). Attempting to free up space..."
  # Find the 10 oldest items inside NAMELIST_RUN
  mapfile -t OLDEST_RUNS < <(
    find "$NAMELIST_RUN" -mindepth 1 -maxdepth 1 -name "wrfout_d01_*" -printf '%T+ %p\n' \
    | sort \
    | head -n 10 \
    | cut -d' ' -f2-
  )

  # Stop if nothing is left to delete (prevents infinite loop)
  if [ "${#OLDEST_RUNS[@]}" -eq 0 ]; then
    echo "ERROR: Less than ${MIN_FREE_GB} GB available and no more runs left to delete."
    exit 1
  fi

  echo "Low disk space (${FREE_GB} GB). Deleting ${#OLDEST_RUNS[@]} oldest runs..."
  for run in "${OLDEST_RUNS[@]}"; do
    echo "Deleting: $run"
    rm -rf "$run"
  done

  FREE_GB=$(get_free_gb)
  echo "Available space after cleanup: ${FREE_GB} GB"
done