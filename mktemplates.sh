#!/bin/bash
#set -x

INFILE=${1}

remove_quotes()
{
    local -n ref=$1
    ref="${ref#\"}"
    ref="${ref%\"}"
}

process_package()
{
    local HEAD="${1}"
    local PREFIX="${2}"

    PACKAGE=$(yq "${HEAD}.package" ${INFILE})
    DESC=$(yq "${HEAD}.desc" ${INFILE})

    remove_quotes PACKAGE
    PREFIX="$([[ -n ${PREFIX} ]] && echo "${PREFIX}-${PACKAGE}" || echo "${PACKAGE}")"
    echo ${HEAD} PREFIX=${PREFIX} PACKAGE=${PACKAGE}

    VIRTUALS=$(yq "${HEAD}.virtuals" ${INFILE})
    DEPENDS=$(yq "${HEAD}.depends" ${INFILE})
    PROVIDES=$(yq "${HEAD}.provides" ${INFILE})

    if [ "${VIRTUALS}" != "null" ]; then
        VIRTUALS_COUNT=$(yq "${HEAD}.virtuals | length" ${INFILE})
        for i in $(seq 0 $(expr $VIRTUALS_COUNT - 1)); do
            process_package "${HEAD}.virtuals[$i]" "${PREFIX}"
        done
    elif [ "${DEPENDS}" != "null" ]; then
        DEPENDS_COUNT=$(yq "${HEAD}.depends | length" ${INFILE})
        for i in $(seq 0 $(expr $DEPENDS_COUNT - 1)); do
            process_package "${HEAD}.depends[$i]" "${PREFIX}"
        done
    fi

}

process_package ''
