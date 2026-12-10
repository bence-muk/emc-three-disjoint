#!/usr/bin/env bash
# Independently checks the 19 main theorems with nanoda (a second Lean 4 kernel written in Rust).
# Run ./build.sh first. Only propext, Classical.choice, and Quot.sound are permitted.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

TC="leanprover/lean4:v4.37.0-rc1"
LV="${MATHLIB_PACKAGES:-$PWD/.lake/packages}"
export LEAN_PATH="$LV/mathlib/.lake/build/lib/lean:$LV/batteries/.lake/build/lib/lean:$LV/aesop/.lake/build/lib/lean:$LV/Qq/.lake/build/lib/lean:$LV/proofwidgets/.lake/build/lib/lean:$LV/plausible/.lake/build/lib/lean:$LV/importGraph/.lake/build/lib/lean:$LV/LeanSearchClient/.lake/build/lib/lean:$LV/Cli/.lake/build/lib/lean:$PWD/build"

files=(BiasedMeasure Shifting Forms Certificate Potential SmallStep TableStep Induction Main Corollaries Remarks)
mkdir -p build/export
T=(emc_p_le_third emc_p_le_third_nu emc_third_eq_iff emc_eq_iff emc_setBernoulli ltf_p13 csoka csoka_eq_iff piP_eq_p fractional_emc fractional_emc_tau fractional_emc_sharp ltf_prob csoka_prob csoka_countable shift_preserves_nu shift_preserves_muP shifted_chain csoka_near_diagonal)
elan run "$TC" leanexport Main Corollaries Remarks -- "${T[@]/#/FullEMC.}" > build/export/T.export || exit 1

cat > build/export/nanoda.json <<EOT
{"export_file_path": "$PWD/build/export/T.export", "use_stdin": false, "num_threads": 6, "stack_size_bytes": 1073741824,
 "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"], "unpermitted_axiom_hard_error": true,
 "nat_extension": true, "string_extension": true,
 "pp_declars": ["FullEMC.emc_p_le_third", "FullEMC.emc_third_eq_iff", "FullEMC.emc_eq_iff", "FullEMC.csoka", "FullEMC.fractional_emc",
   "FullEMC.NoThreeDisjoint", "FullEMC.muP", "FullEMC.starOn", "FullEMC.piP", "FullEMC.nuStar", "FullEMC.IsFracMatching",
   "FullEMC.csoka_near_diagonal"],
 "pp_to_stdout": true, "print_success_message": true}
EOT

{
  date -u +"%Y-%m-%dT%H:%M:%SZ"
  lean +"$TC" --version
  if [[ -f lake-manifest.json ]]; then
    python3 -c 'import json; pkgs=json.load(open("lake-manifest.json"))["packages"]; m=[p for p in pkgs if p["name"]=="mathlib"]; print("mathlib manifest rev:", m[0]["rev"] if m else "unknown")'
  fi
  shasum -a 256 "${files[@]/%/.lean}"
  echo "export sha256: $(shasum -a 256 build/export/T.export | awk '{print $1}')"
  echo "--- nanoda output ---"
} > crosscheck.log

elan run "$TC" nanoda_bin build/export/nanoda.json >> crosscheck.log 2>&1
code=$?
echo "exit code: $code" >> crosscheck.log
tail -2 crosscheck.log
rm -rf build/export
exit "$code"
