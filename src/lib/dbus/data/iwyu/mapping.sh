#!/bin/bash

function run_jq()
{
	local ret=$(command -v 'jq')
	if [ -z "${ret}" ]; then
		printf "jq utility not found in PATH\n"
		exit 7
	fi

	local -r headers=(
		"callback"
		"GKDBusEvent"
		"SIGas2v"
		"SIGb2v"
		"SIGq2v"
		"SIGs2as"
		"SIGs2b"
		"SIGs2D"
#		"SIGs2s"
		"SIGs2v"
		"SIGsG2v"
		"SIGsGM2v"
		"SIGsm2v"
		"SIGss2aG"
		"SIGss2am"
		"SIGss2aP"
		"SIGss2b"
		"SIGss2s"
		"SIGss2v"
		"SIGssyt2b"
		"SIGssyyy2b"
		"SIGv2v"
	)

	local -rA symbols=(
		["GKDBUS::BusConnection"]="lib/dbus/GKDBusConnection.hpp"
	)

	local headers_json
	local symbols_json

	headers_json=$(printf '%s\n' "${headers[@]}" | jq -R . | jq -s .)
	symbols_json=$(
		for symbol in "${!symbols[@]}"; do
			jq -n \
				--arg symbol "${symbol}" \
				--arg header "${symbols[${symbol}]}" \
				'{symbol: $symbol, header: $header}'
		done | jq -s .
	)

	jq_headers_string='
	        (
	            $headers[] |
	            {
	                include: [
	                    ("\"lib/dbus/events/" + . + ".hpp\""), "private",
	                    "\"lib/dbus/GKDBus.hpp\"", "public"
	                ]
	            }
	        )
'
	jq_symbols_string='
			(
	            $symbols[] |
	            {
	                symbol: [
	                    .symbol,
	                    "fwd-decl",
                        ("\"" + .header + "\""),
	                    "public"
	                ]
	            }
			)
'

	if [[ ${#symbols[@]} -gt 0 ]]; then
		jq_headers_string+=","
		jq -n --tab \
		    --argjson headers "${headers_json}" \
		    --argjson symbols "${symbols_json}" \
		"
		    [
				${jq_headers_string}
				${jq_symbols_string}
		    ]
		" > GKDBus.imp
		ret=$?
	else
		jq -n --tab \
		    --argjson headers "${headers_json}" \
		"
		    [
				${jq_headers_string}
		    ]
		" > GKDBus.imp
		ret=$?
	fi

	printf "jq return code: ${ret}\n"
	exit ${ret}
}

run_jq
