#!/bin/bash
set -euo pipefail

# Check passwords by hashing them, calling the prefix API from
# https://www.troyhunt.com/ive-just-launched-pwned-passwords-version-2/#cloudflareprivacyandkanonymity,
# and checking the results.
#
# Returns 1 if the password was found, 0 if not (and >1 on network/HTTP error).

IFS= read -rs -p "Enter password: " pw
echo
thehash=$(printf '%s' "${pw}" | sha1sum | cut -d' ' -f1 | tr 'a-z' 'A-Z')
unset pw

prefix=${thehash:0:5}
suffix=${thehash:5}
url="https://api.pwnedpasswords.com/range/${prefix}"
echo "Contacting ${url}..."
results=$(curl -fsS -H "Add-Padding: true" "${url}" | tr -d '\r')
echo "Checking $(printf '%s\n' "${results}" | wc -l) possibilities..."
echo

while IFS=: read -r subhash count; do
    if [ "${subhash}" = "${suffix}" ] && [ "${count}" -gt 0 ]; then
        echo "Password was found ${count} times"
        exit 1
    fi
done <<< "${results}"

echo "Not found, congrats!"
exit 0
