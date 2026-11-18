# shellcheck shell=bash

MULLE_DOMAIN_RAW_URL_SH='included'

if [ -z "${MULLE_DOMAIN_PARSE_SH}" ]
then
   . "${MULLE_DOMAIN_LIBEXEC_DIR}/mulle-domain-parse.sh" || \
      fail "Could not load mulle-domain-parse.sh"
fi


domain::raw_url::usage()
{
   [ "$#" -ne 0 ] && log_error "$1"

   cat <<EOF >&2
Usage:
   ${MULLE_USAGE_NAME} raw-url [options] <url> <path>

   Compose the raw file URL for a repository node URL. This is used by
   mulle-howto to turn a dependency URL into a BRAIN.md URL.

Options:
   --ref <ref>        : branch or tag (default: parsed tag, branch or HEAD)
   --domain <domain>  : override the parsed domain

Examples:
   ${MULLE_USAGE_NAME} raw-url \\
      https://github.com/mulle-c/mulle-c11/archive/v1.0.0.tar.gz \\
      asset/howto/BRAIN.md
EOF
   exit 1
}


domain::raw_url::main()
{
   log_entry "domain::raw_url::main" "$@"

   local OPTION_DOMAIN=""
   local OPTION_REF=""
   local branch
   local domain
   local host
   local path
   local ref
   local repo
   local scheme
   local scm
   local tag
   local url=""
   local user

   while [ $# -ne 0 ]
   do
      case "$1" in
         -h*|--help|help)
            domain::raw_url::usage
         ;;

         --domain)
            shift
            [ $# -eq 0 ] && domain::raw_url::usage "Missing value for --domain"
            OPTION_DOMAIN="$1"
         ;;

         --ref)
            shift
            [ $# -eq 0 ] && domain::raw_url::usage "Missing value for --ref"
            OPTION_REF="$1"
         ;;

         -*)
            domain::raw_url::usage "Unknown option \"$1\""
         ;;

         *)
            if [ -z "${url}" ]
            then
               url="$1"
            elif [ -z "${path}" ]
            then
               path="$1"
            else
               domain::raw_url::usage "Unexpected argument \"$1\""
            fi
         ;;
      esac

      shift
   done

   [ -z "${url}" ] && domain::raw_url::usage "Missing URL"
   [ -z "${path}" ] && domain::raw_url::usage "Missing path"

   case "${path}" in
      /*|..|../*|*/../*|*/..)
         domain::raw_url::usage "Refusing unsafe path '${path}'"
      ;;
   esac

   local assignments

   assignments="$(domain::parse::main "${url}")" || \
      fail "Could not parse URL '${url}'"

   eval "${assignments}"

   domain="${OPTION_DOMAIN:-${domain}}"
   [ -z "${domain}" ] && fail "Could not determine domain for '${url}'"

   ref="${OPTION_REF:-${tag:-${branch}}}"
   [ -z "${ref}" ] && ref="HEAD"

   domain::plugin::r_compose_raw_url "${domain}" \
                                     "${user}" \
                                     "${repo}" \
                                     "${ref}" \
                                     "${path}" \
                                     "${scheme}" \
                                     "${host}" || exit 1

   printf "%s\n" "${RVAL}"
}