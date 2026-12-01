#!/usr/bin/env bash

# cURL Command:
# curl -s -L \
#     -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36" \
#     -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8" \
#     -H "Accept-Language: en-US,en;q=0.9" \
#     -H "Referer: https://bgp.he.net/" \
#     "https://bgp.he.net/country/{$country_code}" |
#     grep -Pzo '<td><a[^>]*>AS[0-9]+</a></td>\s*<td>[^<]*</td>' |
#     sed -zE 's#</td>[[:space:]]*<td>#\t#g; s#<[^>]*>##g' |
#     tr '\0' '\n' |
#     column -t -s $'\t'

# Very ugly regex. I could've scraped for the title... I just didn't want to.

# Now the actual script...
COUNTRY_CODE=""
OUTPUT_FILE=""

usage() {
  echo "Usage: $0 [ -c COUNTRY CODE TO LOOKUP ]
        [ -o OUTPUT FILE FOR THE SCRAPED ASN + ORGANIZATION ]
        [ -h HELP ]" 1>&2
}

exit_error() {
  usage
  echo "---------------"
  echo "Exiting!"
  exit 1
}

while getopts "c:o:h" opt
do
    case ${opt} in
        c)
            COUNTRY_CODE="${OPTARG}"
            ;;
        o)
            OUTPUT_FILE="${OPTARG}"
            ;;
        h)
            exit_error
            ;;
    esac
done

# Check if COUNTRY_CODE was passed or not.
# Probably should check if a valid country code, but like...
if [[ -z "$COUNTRY_CODE" ]]
then
    echo "[!] Error: Specify the country code to lookup."
    echo ""
    exit_error
fi

response=$(curl -s -L \
            -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36" \
            -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8" \
            -H "Accept-Language: en-US,en;q=0.9" \
            -H "Referer: https://bgp.he.net/" \
            "https://bgp.he.net/country/{$COUNTRY_CODE}" |
            grep -Pzo '<td><a[^>]*>AS[0-9]+</a></td>\s*<td>[^<]*</td>' |
            sed -zE 's#</td>[[:space:]]*<td>#\t#g; s#<[^>]*>##g' |
            tr '\0' '\n' |
            column -t -s $'\t')

# Check if response is empty or not and if output file was passed
if [[ -n "$response" && -n "$OUTPUT_FILE" ]]
then
    
    # Get total results
    # Pipe the variable to wc -l, and use xargs to trim the empty spaces wc adds
    num_results=$(echo "$response" | sort -u | wc -l | xargs)
    
    echo "$response" | sort -u >> "$OUTPUT_FILE"
    
    # Clean, simple quoting
    echo "[*] Wrote $num_results results to output file $OUTPUT_FILE for country code: $COUNTRY_CODE"

elif [[ -n "$response" && -z "$OUTPUT_FILE" ]]
then
    echo "$response" | sort -u
fi