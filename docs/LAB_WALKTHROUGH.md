# Real-World Lab Walkthrough (What Was Actually Built)

Lab implemented in AWS region **ap-south-1 (Mumbai)**. Policies used are in [`../policies/lab`](../policies/lab). Account IDs are redacted in the screenshots.

| Resource | Name / setting |
|---|---|
| S3 bucket | `my-project-vault-2026` (private) |
| Default encryption | SSE-S3 (Amazon S3 managed keys) |
| Versioning | Enabled |
| Bucket policy | `DenyInsecureTransport` (HTTPS only) |
| IAM policy | `S3ReadWriteOnlyPolicy` (list, get, put on this bucket only) |
| Logging | Server access logging enabled |
| Sharing | Pre-signed URLs with a short expiry |

---

## Step 1: Keep the bucket private and prove it

The bucket was created with **Block all public access** on and ACLs disabled. Opening an object's plain URL, with no signature, returns `AccessDenied`:

![Direct access denied](../screenshots/01-private-bucket-direct-access-denied.png)

## Step 2: Bucket policy: allow HTTPS only

**S3** > bucket > **Permissions** > **Bucket policy** > **Edit**. The console banner confirms that public access is blocked because Block Public Access is on.

The policy denies every S3 action when `aws:SecureTransport` is `false`, so plain HTTP requests are refused. Policy: [`bucket-policy-deny-insecure-transport.json`](../policies/lab/bucket-policy-deny-insecure-transport.json).

![Bucket policy editor](../screenshots/02-bucket-policy-deny-insecure-transport.png)

> The resource ARNs in the policy must match the bucket name exactly, including hyphens. The screenshot was taken in the editor before saving.

## Step 3: Least-privilege IAM policy

`S3ReadWriteOnlyPolicy` lets an identity list the bucket and read and write objects in this one bucket. It does **not** allow deleting objects, changing the bucket policy, or touching other buckets. Policy: [`S3ReadWriteOnlyPolicy.json`](../policies/lab/S3ReadWriteOnlyPolicy.json).

![IAM policy](../screenshots/03-iam-policy-s3-read-write.png)

## Step 4: Encryption at rest

**Properties** > **Default encryption**: SSE-S3. Every new object is encrypted automatically with keys that Amazon S3 manages.

![Default encryption](../screenshots/04-default-encryption-sse-s3.png)

## Step 5: Versioning (data protection)

With versioning on, overwriting a file keeps the old copy. `project(AWS).txt` shows two versions, one marked current. Deleting a file only adds a delete marker, so mistakes and ransomware-style overwrites can be undone.

![Object versions](../screenshots/05-versioning-two-versions.png)

## Step 6: Server access logging

**Properties** > **Server access logging** > **Enable**. S3 records each request (requester, time, operation, status) as log files.

![Server access logging](../screenshots/06-server-access-logging.png)

> In this lab the log destination was the data bucket itself. That works, but best practice is a **separate log bucket** so logs do not mix with data and writing a log does not create more logs to track. See the extended guide, Part 7.

## Step 7: Temporary sharing with pre-signed URLs

A pre-signed URL gives time-limited access to one private object without making the bucket public.

1. Select the object > **Object actions** > **Share with a presigned URL**.
2. Choose the validity (1 to 720 minutes in the console) and click **Create presigned URL**. The URL is copied to your clipboard.

![Presigned URL dialog](../screenshots/07-presigned-url-dialog.png)

3. Open the URL in a private window. While valid, the file opens:

![Access works within the time limit](../screenshots/08-presigned-url-access-works.png)

4. After the time passes (a 120-second URL in this test), the same link fails with `AccessDenied` and **Request has expired**:

![Expired URL](../screenshots/09-presigned-url-expired.png)

Console-generated URLs also stop working when your console session expires. Treat any pre-signed URL like a password while it is valid.

## Cleanup
Empty and delete the bucket (emptying removes all versions), delete any log bucket, and delete the IAM policy.
