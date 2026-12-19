# Step-by-Step AWS Console Guide

Follow the parts in order. Take a screenshot at each step marked 📸 (see [SCREENSHOT_CHECKLIST.md](SCREENSHOT_CHECKLIST.md)).
Replace placeholders in the JSON files under [`../policies`](../policies): `YOUR-BUCKET-NAME`, `YOUR-LOG-BUCKET-NAME`, `YOUR-ACCOUNT-ID`, `YOUR-KMS-KEY-ARN`.

> Use a **lab AWS account**, sign in as an **IAM admin user with MFA** (not root), and work in one region (this guide uses **ap-south-1, Mumbai**).
> Before publishing screenshots, hide your account ID, usernames, public IPs, and never capture access keys or tokens.

| Name used | Purpose |
|---|---|
| `my-secure-s3-demo-2026-xyz` | Protected data bucket (choose your own unique name) |
| `my-secure-s3-demo-2026-xyz-logs` | Access-log bucket |
| `alias/s3-secure-demo-key` | Customer-managed KMS key |
| `S3AppSecureAccessPolicy` / `AppS3SecureRole` | Least-privilege app access |

---

## Part 1: Create the KMS key

1. Open **KMS** > **Customer managed keys** > **Create key**.
2. Key type **Symmetric**, usage **Encrypt and decrypt** > **Next**.
3. Alias `s3-secure-demo-key`.
4. Key administrators: your admin IAM user. Key users: leave empty for now (the app role is added later). **Finish**.
5. Open the key and make sure **Automatic key rotation** is enabled. 📸
6. Copy the **key ARN**; you need it in Parts 5 and 6.

## Part 2: Create the secured bucket

1. **S3** > **Create bucket** > General purpose.
2. Name: `my-secure-s3-demo-2026-xyz`, Region: ap-south-1.
3. **Object Ownership:** choose **ACLs disabled (Bucket owner enforced)**.
4. **Block Public Access:** keep **Block all public access** ticked (all four boxes).
5. **Bucket Versioning:** **Enable**.
6. **Default encryption:** **SSE-KMS** > choose **your AWS KMS key** > select `alias/s3-secure-demo-key`. **Bucket Key: Enable**.
7. **Create bucket**. 📸 (settings page and the bucket in the list)

## Part 3: Verify the protection settings

Open the bucket > **Permissions** tab and confirm:
- Block public access (bucket settings): **On**, all four settings
- Object Ownership: **Bucket owner enforced**
- ACL: disabled

Open **Properties** and confirm Versioning **Enabled** and Default encryption **SSE-KMS**. 📸

## Part 4: Add the bucket policy

1. Bucket > **Permissions** > **Bucket policy** > **Edit**.
2. Paste [`../policies/bucket-policy-secure.json`](../policies/bucket-policy-secure.json) after replacing `YOUR-BUCKET-NAME`.
3. **Save changes**. 📸

What it enforces:
| Statement | Effect |
|---|---|
| `DenyInsecureTransport` | Blocks any request not made over HTTPS |
| `DenyOldTLSVersions` | Blocks TLS older than 1.2 |
| `DenyUploadsWithoutKMSEncryption` | Rejects uploads that do not request SSE-KMS |

Because of the last statement, clients must send the encryption header (for the CLI, add `--sse aws:kms`).

## Part 5: Create a least-privilege IAM policy and role

1. **IAM** > **Policies** > **Create policy** > **JSON**.
2. Paste [`../policies/iam-app-role-policy.json`](../policies/iam-app-role-policy.json) with your bucket name and KMS key ARN filled in.
3. Name it `S3AppSecureAccessPolicy` > **Create policy**. 📸
4. **IAM** > **Roles** > **Create role** > **AWS service** > **EC2** > attach `S3AppSecureAccessPolicy` > name `AppS3SecureRole` > **Create role**. 📸

The policy allows list, read and write on this one bucket and use of this one KMS key, with **no delete permission**.

> If the role later gets `AccessDenied` on KMS, open the key in KMS and add `AppS3SecureRole` under **Key users**.

## Part 6: Lifecycle rules

1. Bucket > **Management** > **Create lifecycle rule**.
2. Name `protect-and-optimize`, apply to **all objects** (acknowledge the warning).
3. Tick these actions:
   - Move current versions to **Standard-IA** after **30** days
   - **Permanently delete noncurrent versions** after **30** days
   - **Delete expired object delete markers**
   - **Delete incomplete multipart uploads** after **7** days
4. **Create rule**. 📸

## Part 7: Server access logging

1. Create a second bucket `my-secure-s3-demo-2026-xyz-logs` in the same region with **Block all public access** on, ACLs disabled, and default encryption **SSE-S3** (access-log target buckets cannot use KMS).
2. In the log bucket, add the policy from [`../policies/log-bucket-policy.json`](../policies/log-bucket-policy.json) (fill in the names and your account ID).
3. Open the **data bucket** > **Properties** > **Server access logging** > **Edit** > **Enable**, choose the log bucket, prefix `access-logs/` > **Save changes**. 📸

Log delivery can take several hours, so check the log bucket later.

## Part 8: CloudTrail data events

1. **CloudTrail** > **Trails** > create a trail (or edit an existing one), for example `s3-data-trail`.
2. In **Data events**, choose **S3**, select your data bucket, and log **Read** and **Write**.
3. **Save**. 📸

This records every object-level API call (who read, wrote or deleted what). Data events are billed per event, so delete the trail after the lab.

## Part 9: Optional protections

- **Protect old versions (policy):** add the statement in [`../policies/bucket-policy-protect-versions-optional.json`](../policies/bucket-policy-protect-versions-optional.json) so only your admin user can delete object versions.
- **Restrict to approved principals:** [`../policies/bucket-policy-restrict-principals-optional.json`](../policies/bucket-policy-restrict-principals-optional.json). **Always include your own admin ARN** or you can lock yourself out.
- **Object Lock:** bucket > **Properties** > **Object Lock**. Use **Governance** mode in a lab. **Compliance** mode cannot be shortened or removed by anyone, including root, until it expires.
- **Replication:** create a second versioned bucket in another region, then **Management** > **Replication rules** > **Create replication rule**.
- **MFA Delete:** can only be enabled by the root user with the CLI and is not needed for this lab.

## Part 10: Check for unintended public access

1. **IAM** > **Access Analyzer** > create an analyzer (external access, current account) if you do not have one.
2. Open **Findings** and confirm there are no findings for your bucket. 📸
3. In the S3 console, the buckets list should show **Access: Bucket and objects not public**.

## Part 11: Run the tests

Run the commands in [TESTING.md](TESTING.md) or the script `../scripts/test-s3-security.sh`. Take a screenshot of each denied and allowed result. 📸

## Part 12: Clean up (lab accounts)

1. Delete the CloudTrail data-events trail (or remove the S3 data events).
2. Data bucket: **Empty** (this removes all versions), then **Delete**.
3. Log bucket: **Empty**, then **Delete**.
4. KMS: select the key > **Key actions** > **Schedule key deletion** (minimum 7 days).
5. IAM: delete `AppS3SecureRole` and `S3AppSecureAccessPolicy`.
6. Delete the Access Analyzer if you created it only for this lab.
