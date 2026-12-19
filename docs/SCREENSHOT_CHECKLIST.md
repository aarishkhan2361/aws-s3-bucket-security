# Screenshot Checklist

Images live in [`../screenshots`](../screenshots). Hide account IDs, usernames, public IPs, tokens and pre-signed URL signatures.

## Captured (lab)

| # | File | Shows |
|---|---|---|
| 1 | `01-private-bucket-direct-access-denied.png` | Object URL without signature returns `AccessDenied` |
| 2 | `02-bucket-policy-deny-insecure-transport.png` | Bucket policy editor with the HTTPS-only deny (retake after saving, see below) |
| 3 | `03-iam-policy-s3-read-write.png` | `S3ReadWriteOnlyPolicy` JSON |
| 4 | `04-default-encryption-sse-s3.png` | Default encryption SSE-S3 |
| 5 | `05-versioning-two-versions.png` | Object with two versions |
| 6 | `06-server-access-logging.png` | Server access logging enabled |
| 7 | `07-presigned-url-dialog.png` | Share with a pre-signed URL dialog |
| 8 | `08-presigned-url-access-works.png` | File opens while the URL is valid |
| 9 | `09-presigned-url-expired.png` | `Request has expired` after the time limit |

## Recommended additions

| # | File | Shows |
|---|---|---|
| 10 | `10-bucket-policy-saved.png` | Saved bucket policy under Permissions (replaces/confirms #2; resource ARNs must use hyphens exactly like the bucket name) |
| 11 | `11-block-public-access.png` | Permissions tab with all four Block Public Access settings On |
| 12 | `12-object-ownership-acls-disabled.png` | Object Ownership: bucket owner enforced |
| 13 | `13-test-http-denied.png` | Upload over plain HTTP denied |
| 14 | `14-versions-delete-marker.png` | Delete marker and restore |
| 15 | `15-test-role-denied.png` | Delete or policy change denied for the least-privilege identity |
| 16 | `16-access-analyzer.png` | No public findings |
| 17 | `17-separate-log-bucket.png` | Logging to a dedicated log bucket |
| 18 | `18-kms-encryption.png` | SSE-KMS and key rotation (extended design) |
| 19 | `19-lifecycle-rule.png` | Lifecycle rule (extended design) |
| 20 | `20-cloudtrail-data-events.png` | CloudTrail S3 data events (extended design) |
