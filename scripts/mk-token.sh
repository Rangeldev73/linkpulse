#!/usr/bin/env bash
# Development helper: signs short-lived JWTs (HS256) with the secret from .env.
# Usage (from the repository root):  source scripts/mk-token.sh
# Defines TOKEN (sub=alice) and STRANGER (sub=bob), both valid for one hour.
# The services only validate tokens; there is intentionally no login endpoint.

set -a
# shellcheck disable=SC1090
source <(tr -d '\r' < .env)
set +a

mk_token() {
  python3 -c 'import base64,hashlib,hmac,json,os,sys,time
s = base64.b64decode(os.environ["LINK_SERVICE_JWT_SECRET_BASE64"])
b = lambda x: base64.urlsafe_b64encode(x).rstrip(b"=")
h = b(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
p = b(json.dumps({"sub": sys.argv[1], "exp": int(time.time()) + 3600}).encode())
print((h + b"." + p + b"." + b(hmac.new(s, h + b"." + p, hashlib.sha256).digest())).decode())' "$1"
}

export TOKEN=$(mk_token alice)
export STRANGER=$(mk_token bob)
echo "tokens ready (TOKEN=alice, STRANGER=bob)"
