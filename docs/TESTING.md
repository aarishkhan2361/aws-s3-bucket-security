# Testing Commands

Set these variables first (replace the values). Run the commands from AWS CloudShell, or from an EC2 instance with `AppS3SecureRole` attached.

```bash
export BUCKET=my-secure-s3-demo-2026-xyz
export REGION=ap-south-1
export KMS_KEY_ARN=arn:aws:kms:ap-south-1:<account-id>:key/<key-id>
echo "hello s3 security" > hello.txt
```

| # | Test | Command | Expected result |
|---|---|---|---|
| 1 | Anonymous read is blocked | `curl -I https://$BUCKET.s3.$REGION.amazonaws.com/hello.txt` | `403 Forbidden` |
| 2 | Public bucket policy is rejected | In the console, try to add a policy with `"Principal": "*"` and `s3:GetObject` allow | Save fails because Block Public Access is on |
| 3 | Plain HTTP is denied | `aws s3 cp hello.txt s3://$BUCKET/ --sse aws:kms --endpoint-url http://s3.$REGION.amazonaws.com` | `AccessDenied` (explicit deny, TLS required) |
| 4 | Upload without encryption header is denied | `aws s3 cp hello.txt s3://$BUCKET/` | `AccessDenied` |
| 5 | Upload with SSE-KMS works | `aws s3 cp hello.txt s3://$BUCKET/ --sse aws:kms --sse-kms-key-id $KMS_KEY_ARN` | `upload: ./hello.txt ...` |
| 6 | Object is encrypted with your key | `aws s3api head-object --bucket $BUCKET --key hello.txt` | `ServerSideEncryption: aws:kms` and your key ID |
| 7 | Versioning keeps history | Upload a changed `hello.txt` again, then `aws s3api list-object-versions --bucket $BUCKET --prefix hello.txt` | Two versions listed |
| 8 | Delete is reversible | `aws s3 rm s3://$BUCKET/hello.txt`, then list versions | A delete marker appears; old versions still exist |
| 9 | Restore the object | `aws s3api delete-object --bucket $BUCKET --key hello.txt --version-id <delete-marker-version-id>` | File is visible again |
| 10 | Pre-signed URL is temporary | `aws s3 presign s3://$BUCKET/hello.txt --expires-in 60`, open the URL, wait 60 seconds, open it again | Works first, then `AccessDenied` / `Request has expired` |
| 11 | Least privilege on the app role | From the EC2 role: `aws s3api put-bucket-policy ...` or `aws s3 rm s3://$BUCKET/hello.txt` | `AccessDenied` (no admin or delete rights) |
| 12 | Logs are delivered | Check the log bucket under `access-logs/` after a few hours | Log files present |
| 13 | CloudTrail data events | CloudTrail > Event history / S3 log bucket for the trail | Read and write calls recorded with the caller identity |
| 14 | No public findings | IAM Access Analyzer > Findings | No findings for the bucket |

## Notes
- Test 11 requires running as the app role. As an admin you will be allowed.
- Test 3 works because the CLI can be pointed at an HTTP endpoint on purpose; real clients default to HTTPS.
- Never share a pre-signed URL you want kept private: anyone holding it can use it until it expires.
- Do not paste or screenshot temporary credentials.
