#!/usr/bin/env bash
# Map an airport-style region code (e.g. IAD) or a full region name
# (e.g. us-east-1) to a service's AWS account ID in that region.
# Region and service matching is case-insensitive.
#
# Usage: regid.sh [--service SERVICE] <REGION_CODE|REGION_NAME>
#   SERVICE: api_v1, api_v2, ingestion_v1, ingestion_v2,
#            l3nts_v1, l3nts_acquisition, l3nts_exporters
#   The default is REGID_DEFAULT from .env, or api_v1 if unset.
# Examples:
#   regid.sh IAD                      # api_v1 account in us-east-1
#   regid.sh --service ingestion_v1 us-east-1
#
# Account IDs come from ACCOUNT_<SERVICE>_<CODE> variables in the repo's .env,
# e.g. ACCOUNT_API_V1_IAD. A value of "null" means the service has no account
# in that region.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"

SERVICES=(api_v1 api_v2 ingestion_v1 ingestion_v2 l3nts_v1 l3nts_acquisition l3nts_exporters)

usage() {
    echo "Usage: $(basename "$0") [--service SERVICE] <REGION_CODE|REGION_NAME>" >&2
    echo "  SERVICE: ${SERVICES[*]} (default: ${REGID_DEFAULT:-api_v1})" >&2
    return 2
}

regid() {
    local service="${REGID_DEFAULT:-api_v1}" region=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --service)
                [[ $# -ge 2 && -n "$2" ]] || { echo "Error: --service needs a value" >&2; usage; return 2; }
                service="$2"; shift 2 ;;
            --service=*)
                service="${1#*=}"; shift
                [[ -n "$service" ]] || service="${REGID_DEFAULT:-api_v1}" ;;
            -h|--help)
                usage; return 2 ;;
            -*)
                echo "Error: unknown option '$1'" >&2; usage; return 2 ;;
            *)
                [[ -z "$region" ]] || { echo "Error: more than one region given" >&2; usage; return 2; }
                region="$1"; shift ;;
        esac
    done

    [[ -n "$region" ]] || { usage; return 2; }

    # Normalise the service to its canonical spelling.
    local s svc=""
    for s in "${SERVICES[@]}"; do
        if [[ "${s,,}" == "${service,,}" ]]; then
            svc="$s"
            break
        fi
    done
    if [[ -z "$svc" ]]; then
        echo "Error: unknown service '${service}' (use: ${SERVICES[*]})" >&2
        return 1
    fi

    local code
    case "${region,,}" in
        abx|ap-isog-east-1)    code=ABX ;;
        akl|ap-southeast-6)    code=AKL ;;
        ale|us-isof-south-1)   code=ALE ;;
        apa|us-iso-west-1)     code=APA ;;
        arn|eu-north-1)        code=ARN ;;
        bah|me-south-1)        code=BAH ;;
        bjs|cn-north-1)        code=BJS ;;
        bkk|ap-southeast-7)    code=BKK ;;
        bom|ap-south-1)        code=BOM ;;
        cdg|eu-west-3)         code=CDG ;;
        cgk|ap-southeast-3)    code=CGK ;;
        cmh|us-east-2)         code=CMH ;;
        cpt|af-south-1)        code=CPT ;;
        dal|us-south-1)        code=DAL ;;
        dca|us-iso-east-1)     code=DCA ;;
        dub|eu-west-1)         code=DUB ;;
        dwc|me-central-2)      code=DWC ;;
        dxb|me-central-1)      code=DXB ;;
        ffz|us-isob-west-1)    code=FFZ ;;
        fra|eu-central-1)      code=FRA ;;
        gru|sa-east-1)         code=GRU ;;
        hkg|ap-east-1)         code=HKG ;;
        hyd|ap-south-2)        code=HYD ;;
        iad|us-east-1)         code=IAD ;;
        icn|ap-northeast-2)    code=ICN ;;
        kix|ap-northeast-3)    code=KIX ;;
        kul|ap-southeast-5)    code=KUL ;;
        lck|us-isob-east-1)    code=LCK ;;
        lhr|eu-west-2)         code=LHR ;;
        ltw|us-isof-east-1)    code=LTW ;;
        mdw|us-northeast-1)    code=MDW ;;
        mel|ap-southeast-4)    code=MEL ;;
        mxp|eu-south-1)        code=MXP ;;
        ncl|eu-isoe-west-1)    code=NCL ;;
        nrt|ap-northeast-1)    code=NRT ;;
        osu|us-gov-east-1)     code=OSU ;;
        pdt|us-gov-west-1)     code=PDT ;;
        pdx|us-west-2)         code=PDX ;;
        qro|mx-central-1)      code=QRO ;;
        ruh|me-west-1)         code=RUH ;;
        scl|sa-west-1)         code=SCL ;;
        sfo|us-west-1)         code=SFO ;;
        sin|ap-southeast-1)    code=SIN ;;
        syd|ap-southeast-2)    code=SYD ;;
        thf|eusc-de-east-1)    code=THF ;;
        tlv|il-central-1)      code=TLV ;;
        tpe|ap-east-2)         code=TPE ;;
        yul|ca-central-1)      code=YUL ;;
        yyc|ca-west-1)         code=YYC ;;
        zaz|eu-south-2)        code=ZAZ ;;
        zhy|cn-northwest-1)    code=ZHY ;;
        zrh|eu-central-2)      code=ZRH ;;
        *)
            echo "Error: unknown region '${region}'" >&2
            return 1
            ;;
    esac

    local var="ACCOUNT_${svc^^}_${code}"
    if [[ -z "${!var:-}" ]]; then
        echo "Error: no ${svc} account for ${region} (${var} is not set in .env)" >&2
        return 1
    fi
    echo "${!var}"
}

regid "$@"
