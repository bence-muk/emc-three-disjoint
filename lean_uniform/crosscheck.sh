#!/usr/bin/env bash
# Independently checks the 24 main theorems with nanoda (a second Lean 4 kernel written in Rust).
# Run ./build.sh first. Only propext, Classical.choice, and Quot.sound are permitted.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

TC="leanprover/lean4:v4.37.0-rc1"
LV="${MATHLIB_PACKAGES:-$PWD/.lake/packages}"
export LEAN_PATH="$LV/mathlib/.lake/build/lib/lean:$LV/batteries/.lake/build/lib/lean:$LV/aesop/.lake/build/lib/lean:$LV/Qq/.lake/build/lib/lean:$LV/proofwidgets/.lake/build/lib/lean:$LV/plausible/.lake/build/lib/lean:$LV/importGraph/.lake/build/lib/lean:$LV/LeanSearchClient/.lake/build/lib/lean:$LV/Cli/.lake/build/lib/lean:$PWD/build"

files=(Slice Families NearStar Cube Levels Tail Forms Certificate Potential SmallStep TableStep Functions Stability Uniform
  EndCertificate EndPotential EndLemma SliceMean SliceEnd Front Compare LargeR Main Corollary)
mkdir -p build/export
T=(U1 U2 emc_uniform_10sqrt emc_uniform_10sqrt_eq_iff emc_large_r emc_large_r_eq_iff near_star_lemma "stability_S'" stability_cor lemma1_fun E0 E2 E3 end_lemma two_sided_stability slice_end
  EMC_all_n emc_diagonal star_lt_clique clique_lt_star U1_all emc2_step emc2_of_diagonal slice_end_fails_c_zero)
elan run "$TC" leanexport Corollary -- "${T[@]/#/UniformEMC.}" > build/export/T.export || exit 1

cat > build/export/nanoda.json <<EOT
{"export_file_path": "$PWD/build/export/T.export", "use_stdin": false, "num_threads": 6, "stack_size_bytes": 1073741824,
 "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"], "unpermitted_axiom_hard_error": true,
 "nat_extension": true, "string_extension": true,
 "pp_declars": ["UniformEMC.U1", "UniformEMC.U2", "UniformEMC.emc_uniform_10sqrt", "UniformEMC.emc_large_r", "UniformEMC.near_star_lemma",
   "UniformEMC.stability_S'", "UniformEMC.E0", "UniformEMC.E2", "UniformEMC.E3", "UniformEMC.end_lemma", "UniformEMC.NoThreeDisjoint", "UniformEMC.dPart",
   "UniformEMC.missing", "UniformEMC.SI", "UniformEMC.HDep", "UniformEMC.EndDep", "UniformEMC.Ex", "UniformEMC.lk", "UniformEMC.dl", "UniformEMC.G",
   "UniformEMC.Gh", "UniformEMC.H", "UniformEMC.G_h", "UniformEMC.Eh", "UniformEMC.h_end", "UniformEMC.EMC_all_n", "UniformEMC.U1_all",
   "UniformEMC.EMC2", "UniformEMC.emc2_of_diagonal", "UniformEMC.slice_end_fails_c_zero"],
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
