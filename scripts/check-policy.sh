#!/bin/bash

tfplan=$1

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

tofu show -json "$tfplan" >"${tfplanjson}" &&
  docker run --rm -v "$PWD:/project" openpolicyagent/conftest test "${tfplanjson}"
