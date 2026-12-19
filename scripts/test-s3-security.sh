#!/usr/bin/env bash
# Quick automated checks for the S3 security project.
# Usage: BUCKET=my-bucket REGION=ap-south-1 KMS_KEY_ARN=arn:... ./test-s3-security.sh
set -u

: "${BUCKET:?Set BUCKET}"
: "${REGION:?Set REGION}"
: "${KMS_KEY_ARN:?Set KMS_KEY_ARN}"

TMP="$(mktemp)"
echo "s3 security test $(date -u +%FT%TZ)" > "$TMP"
KEY="test-$(date +%s).txt"
pass=0; fail=0

check() {  # check "name" expected(0=success,1=failure) command...
  local name="$1" expect="$2"; shift 2
  if "$@" >/dev/null 2>&1; then rc=0; else rc=1; fi
  if [ "$rc" -eq "$expect" ]; then
    echo "PASS  $name"; pass=$((pass+1))
  else
    echo "FAIL  $name"; fail=$((fail+1))
  fi
}

echo "Bucket: $BUCKET ($REGION)"
echo "------------------------------------------"

# 1. Anonymous access must fail (curl -f returns non-zero on HTTP 4xx)
check "Anonymous read is blocked"            1 curl -sf "https://$BUCKET.s3.$REGION.amazonaws.com/$KEY"

# 2. Plain HTTP must be denied
check "HTTP (non-TLS) upload is denied"      1 aws s3 cp "$TMP" "s3://$BUCKET/$KEY" --sse aws:kms --endpoint-url "http://s3.$REGION.amazonaws.com" --region "$REGION"

# 3. Upload without encryption header must be denied
check "Upload without SSE-KMS is denied"     1 aws s3 cp "$TMP" "s3://$BUCKET/$KEY" --region "$REGION"

# 4. Upload with SSE-KMS must succeed
check "Upload with SSE-KMS succeeds"         0 aws s3 cp "$TMP" "s3://$BUCKET/$KEY" --sse aws:kms --sse-kms-key-id "$KMS_KEY_ARN" --region "$REGION"

# 5. Object must report KMS encryption
ENC="$(aws s3api head-object --bucket "$BUCKET" --key "$KEY" --region "$REGION" --query ServerSideEncryption --output text 2>/dev/null)"
if [ "$ENC" = "aws:kms" ]; then echo "PASS  Object encrypted with aws:kms"; pass=$((pass+1)); else echo "FAIL  Object encryption is '$ENC'"; fail=$((fail+1)); fi

# 6. Versioning must be enabled
VER="$(aws s3api get-bucket-versioning --bucket "$BUCKET" --region "$REGION" --query Status --output text 2>/dev/null)"
if [ "$VER" = "Enabled" ]; then echo "PASS  Versioning enabled"; pass=$((pass+1)); else echo "FAIL  Versioning is '$VER'"; fail=$((fail+1)); fi

# 7. Block Public Access must be fully on
BPA="$(aws s3api get-public-access-block --bucket "$BUCKET" --region "$REGION" --query 'PublicAccessBlockConfiguration.[BlockPublicAcls,IgnorePublicAcls,BlockPublicPolicy,RestrictPublicBuckets]' --output text 2>/dev/null)"
if [ "$BPA" = "True	True	True	True" ]; then echo "PASS  Block Public Access fully enabled"; pass=$((pass+1)); else echo "FAIL  Block Public Access is '$BPA'"; fail=$((fail+1)); fi

# 8. Pre-signed URL works now
URL="$(aws s3 presign "s3://$BUCKET/$KEY" --expires-in 60 --region "$REGION")"
check "Pre-signed URL works (60s validity)"  0 curl -sf -o /dev/null "$URL"

# Clean up the test object (creates a delete marker; old version stays until lifecycle expires it)
aws s3 rm "s3://$BUCKET/$KEY" --region "$REGION" >/dev/null 2>&1
rm -f "$TMP"

echo "------------------------------------------"
echo "Passed: $pass   Failed: $fail"
[ "$fail" -eq 0 ]
