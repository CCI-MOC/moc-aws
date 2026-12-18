#!/bin/bash
#
# check-policy.sh <tfplan> [policy-dir]
#
# <tfplan> is checked against the conftest policies in [policy-dir] (an
# absolute path, or a path relative to $PWD). If omitted, conftest falls
# back to its default of a `policy/` directory under $PWD. This lets a
# plan run from a different OpenTofu project directory still be checked
# against a shared, centrally located policy directory.

tfplan=$1
policydir=$2

if [[ -z "$tfplan" ]]; then
  echo "ERROR: no plan" >&2
  exit 1
fi

if ! [[ -f "$tfplan" ]]; then
  echo "ERROR: plan $tfplan does not exist" >&2
  exit 1
fi

tfplanjson=$(mktemp tfplanXXXXXX.json)
trap 'rm -f "${tfplanjson}"' EXIT

mount_args=(-v "$PWD:/project")
if [[ -n "$policydir" ]]; then
  if ! [[ -d "$policydir" ]]; then
    echo "ERROR: policy directory $policydir does not exist" >&2
    exit 1
  fi
  mount_args+=(-v "$(cd "$policydir" && pwd):/project/policy:ro")
fi

tofu show -json "$tfplan" >"${tfplanjson}" &&
  docker run --rm "${mount_args[@]}" openpolicyagent/conftest test "${tfplanjson}"
