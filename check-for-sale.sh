#!/usr/bin/env bash
# Check the _for-sale records (RFC 10023) of a domain. Needs: dig. Usage: ./check-for-sale.sh example.com
set -u
LC_ALL=C
d=${1:-}
[[ $d =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)+$ ]] || { echo "Usage: $0 example.com" >&2; exit 2; }
out=$(dig +short +time=3 +tries=2 TXT "_for-sale.$d") || { echo "DNS lookup failed" >&2; exit 2; }

valid=0
while IFS= read -r line; do
  [[ $line == \"* ]] || continue                       # skip CNAME targets
  if [[ $line == *'" "'* ]]; then echo "WARN  split into several strings, use one:  $line"; continue; fi
  txt=${line#\"}; txt=${txt%\"}
  case $txt in
    'v=FORSALE1;'*) ;;
    *) echo "SKIP  does not start with v=FORSALE1;     $txt"; continue ;;
  esac
  valid=1; c=${txt#v=FORSALE1;}
  if   [[ $c =~ ^fval=[A-Z]+[0-9]+(\.[0-9]+)?$ ]]; then echo "OK    price    ${c#fval=}"
  elif [[ $c =~ ^furi=(https?|mailto|tel):.+ ]];   then echo "OK    contact  ${c#furi=}"
  elif [[ $c =~ ^ftxt=.+ ]];                       then echo "OK    note     ${c#ftxt=}"
  elif [[ $c =~ ^fcod=.+ ]];                       then echo "OK    code     ${c#fcod=}"
  elif [[ -z $c ]];                                then echo "OK    for sale, no details"
  else echo "WARN  for sale, but this part is not valid: $c"; fi
done <<< "$out"

if (( valid )); then echo "=> $d is marked as for sale"; else echo "=> $d has no valid _for-sale record"; exit 1; fi
