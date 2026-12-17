#!/usr/bin/env bash
# Map an airport-style region code (e.g. IAD) or a full region name
# (e.g. us-east-1) to its AWS account ID. Matching is case-insensitive.
# Usage: regid.sh <REGION_CODE|REGION_NAME>
# Account IDs come from ACCOUNT_<CODE> variables in the repo's .env.
# Some regions intentionally map to "null".

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"

regid() {
    if [[ $# -ne 1 ]]; then
        echo "Usage: $(basename "$0") <REGION_CODE|REGION_NAME>" >&2
        return 2
    fi

    local key var=""
    key="$(echo "${1:-}" | tr '[:upper:]' '[:lower:]')"

    case "$key" in
        abx|ap-isog-east-1)    var=ACCOUNT_ABX ;;
        akl|ap-southeast-6)    var=ACCOUNT_AKL ;;
        ale|us-isof-south-1)   var=ACCOUNT_ALE ;;
        apa|us-iso-west-1)     var=ACCOUNT_APA ;;
        arn|eu-north-1)        var=ACCOUNT_ARN ;;
        bah|me-south-1)        var=ACCOUNT_BAH ;;
        bjs|cn-north-1)        var=ACCOUNT_BJS ;;
        bkk|ap-southeast-7)    var=ACCOUNT_BKK ;;
        bom|ap-south-1)        var=ACCOUNT_BOM ;;
        cdg|eu-west-3)         var=ACCOUNT_CDG ;;
        cgk|ap-southeast-3)    var=ACCOUNT_CGK ;;
        cmh|us-east-2)         var=ACCOUNT_CMH ;;
        cpt|af-south-1)        var=ACCOUNT_CPT ;;
        dal|us-south-1)        var=ACCOUNT_DAL ;;
        dca|us-iso-east-1)     var=ACCOUNT_DCA ;;
        dub|eu-west-1)         var=ACCOUNT_DUB ;;
        dwc|me-central-2)      echo "null" ;;
        dxb|me-central-1)      echo "null" ;;
        ffz|us-isob-west-1)    var=ACCOUNT_FFZ ;;
        fra|eu-central-1)      var=ACCOUNT_FRA ;;
        gru|sa-east-1)         var=ACCOUNT_GRU ;;
        hkg|ap-east-1)         var=ACCOUNT_HKG ;;
        hyd|ap-south-2)        var=ACCOUNT_HYD ;;
        iad|us-east-1)         var=ACCOUNT_IAD ;;
        icn|ap-northeast-2)    var=ACCOUNT_ICN ;;
        kix|ap-northeast-3)    var=ACCOUNT_KIX ;;
        kul|ap-southeast-5)    var=ACCOUNT_KUL ;;
        lck|us-isob-east-1)    var=ACCOUNT_LCK ;;
        lhr|eu-west-2)         var=ACCOUNT_LHR ;;
        ltw|us-isof-east-1)    var=ACCOUNT_LTW ;;
        mdw|us-northeast-1)    var=ACCOUNT_MDW ;;
        mel|ap-southeast-4)    var=ACCOUNT_MEL ;;
        mxp|eu-south-1)        var=ACCOUNT_MXP ;;
        ncl|eu-isoe-west-1)    var=ACCOUNT_NCL ;;
        nrt|ap-northeast-1)    var=ACCOUNT_NRT ;;
        osu|us-gov-east-1)     var=ACCOUNT_OSU ;;
        pdt|us-gov-west-1)     var=ACCOUNT_PDT ;;
        pdx|us-west-2)         var=ACCOUNT_PDX ;;
        qro|mx-central-1)      var=ACCOUNT_QRO ;;
        ruh|me-west-1)         var=ACCOUNT_RUH ;;
        scl|sa-west-1)         var=ACCOUNT_SCL ;;
        sfo|us-west-1)         var=ACCOUNT_SFO ;;
        sin|ap-southeast-1)    var=ACCOUNT_SIN ;;
        syd|ap-southeast-2)    var=ACCOUNT_SYD ;;
        thf|eusc-de-east-1)    var=ACCOUNT_THF ;;
        tlv|il-central-1)      var=ACCOUNT_TLV ;;
        tpe|ap-east-2)         var=ACCOUNT_TPE ;;
        yul|ca-central-1)      var=ACCOUNT_YUL ;;
        yyc|ca-west-1)         var=ACCOUNT_YYC ;;
        zaz|eu-south-2)        var=ACCOUNT_ZAZ ;;
        zhy|cn-northwest-1)    var=ACCOUNT_ZHY ;;
        zrh|eu-central-2)      var=ACCOUNT_ZRH ;;
        *)
            echo "Error: unknown region '${1:-}'" >&2
            return 1
            ;;
    esac

    # "null" regions already printed their answer above.
    [[ -n "$var" ]] || return 0

    if [[ -z "${!var:-}" ]]; then
        echo "Error: ${var} is not set in .env" >&2
        return 1
    fi
    echo "${!var}"
}

regid "$@"
