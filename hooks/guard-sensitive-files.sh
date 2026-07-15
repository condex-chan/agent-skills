#!/bin/bash
# PreToolUse hook: Block writes to sensitive files
INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // ""' 2>/dev/null)

SENSITIVE_PATTERNS=('.env' 'credentials' 'secret' '.pem' '.key' 'id_rsa')

for pattern in "${SENSITIVE_PATTERNS[@]}"; do
  case "$(basename "$FILE")" in
    *${pattern}*)
      cat >&2 <<EOF
{"decision":"block","reason":"機密ファイルへの書き込みをブロック: $FILE"}
EOF
      exit 2
      ;;
  esac
done
exit 0
