# Implementing Amazon Simple Storage Service (Amazon S3) Bucket Security, Access Control, and Data Protection

![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900)
![S3](https://img.shields.io/badge/Service-Amazon%20S3-569A31)
![Security](https://img.shields.io/badge/Focus-Encryption%20%7C%20Access%20Control%20%7C%20Data%20Protection-success)
![Terraform](https://img.shields.io/badge/Optional-Terraform-7B42BC)
![License](https://img.shields.io/badge/License-MIT-blue)

A hands-on project that secures an Amazon S3 bucket end to end: private by default, controlled access with IAM and bucket policies, encryption in transit and at rest, versioning for data protection, access logging, and temporary sharing with pre-signed URLs. It is implemented in the **AWS Console** (with evidence screenshots), plus an **extended hardened design** with ready-to-use policies, a test script, and optional **Terraform**.

## Table of Contents

1. [Project Summary](#1-project-summary)
2. [Problem Statement](#2-problem-statement)
3. [Why This Matters](#3-why-this-matters)
4. [Solution Overview](#4-solution-overview)
5. [Objectives and Scope](#5-objectives-and-scope)
6. [Core S3 Security Concepts](#6-core-s3-security-concepts)
7. [How S3 Decides Access](#7-how-s3-decides-access)
8. [Architecture](#8-architecture)
9. [Lab Implementation and Evidence](#lab-implementation-and-evidence)
10. [Repository Structure](#10-repository-structure)
11. [Extended Hardened Design](#11-extended-hardened-design)
12. [Testing and Verification](#12-testing-and-verification)
13. [Monitoring and Maintenance](#13-monitoring-and-maintenance)
14. [Cost Considerations](#14-cost-considerations)
15. [Troubleshooting](#15-troubleshooting)
16. [Limitations](#16-limitations)
17. [Best Practices Applied](#17-best-practices-applied)
18. [Future Enhancements](#18-future-enhancements)
19. [Learning Outcomes](#19-learning-outcomes)
20. [Glossary](#20-glossary)
21. [FAQ](#21-faq)
22. [References](#22-references)
23. [License](#23-license)

---

## 1. Project Summary

| Item | Details |
|---|---|
| **Project name** | Implementing Amazon S3 Bucket Security, Access Control, and Data Protection |
| **Domain** | Cloud security, storage security, data protection |
| **Cloud provider** | Amazon Web Services (AWS), region ap-south-1 (Mumbai) |
| **Main method** | AWS Management Console, implemented and verified in a real AWS account |
| **Extended method** | Hardened policies (`policies/`), test script (`scripts/`), optional Terraform (`terraform/`) |
| **Core idea** | Keep data private, grant least-privilege access, encrypt everywhere, keep recoverable history, and log access |
| **Deliverables** | Policies, secured bucket, encryption, versioning, logging, pre-signed URL demo, screenshots, documentation |

---

## 2. Problem Statement

Amazon S3 stores everything from website assets to backups and customer records. Because it is easy to use, buckets are often created quickly and left in an unsafe state:

1. **Accidental public exposure.** A single wrong permission or ACL makes a bucket world-readable. Misconfigured public buckets are one of the most common causes of cloud data leaks.
2. **Over-broad permissions.** Policies with `s3:*` on `*` give users and applications far more access than they need.
3. **Unencrypted data.** Data stored or sent without encryption can be read if storage is accessed improperly or traffic is intercepted.
4. **No protection against deletion or overwrite.** Without versioning, one wrong command, a bug, or ransomware-style activity can destroy data permanently.
5. **Insecure sharing.** Teams make a bucket or object public just to share one file, or send long-lived links.
6. **No visibility.** Without logs, nobody can say who accessed or changed which object.
7. **Manual, inconsistent setup.** Settings differ between buckets and cannot be reviewed or repeated.

### The core problem

> *How can an organization store data in S3 so that it stays private, is accessed only by the right identities with the least privilege, is encrypted in transit and at rest, can be recovered after mistakes, and is fully auditable?*

---

## 3. Why This Matters

| Risk | What happens | How this project mitigates it |
|---|---|---|
| Public bucket / object | Anyone on the internet reads private data | Block Public Access on, ACLs disabled, direct URL returns `AccessDenied` |
| Over-permissioned identity | A compromised account reads or deletes everything | IAM policy allows only list/read/write on one bucket, no delete |
| Eavesdropping / man-in-the-middle | Data read while in transit | Bucket policy denies any request not made over HTTPS (TLS 1.2+ in the extended design) |
| Data at rest exposed | Storage-level access reveals content | Default server-side encryption (SSE-S3 in the lab, SSE-KMS in the extended design) |
| Accidental or malicious delete/overwrite | Data lost permanently | Versioning keeps previous versions; deletes become delete markers |
| Unsafe sharing | Public links, permanent links | Pre-signed URLs that expire automatically |
| No audit trail | Cannot investigate incidents | Server access logging (and CloudTrail data events in the extended design) |
| Inconsistent configuration | Each bucket set up differently | Documented steps, versioned JSON policies, optional Terraform |

---

## 4. Solution Overview

A layered ("defense in depth") design for the bucket:

1. **Access layer:** Block Public Access, ACLs disabled (bucket owner enforced), least-privilege IAM policy, bucket policy.
2. **Transport layer:** HTTPS enforced through a `Deny` on `aws:SecureTransport = false`.
3. **Encryption layer:** default server-side encryption for every object.
4. **Data protection layer:** versioning, plus lifecycle rules, Object Lock, and replication as extensions.
5. **Sharing layer:** time-limited pre-signed URLs instead of public access.
6. **Audit layer:** server access logs and CloudTrail data events.
7. **Automation layer (optional):** the same design as Terraform.

---

## 5. Objectives and Scope

### Objectives
- Keep the bucket and its objects private.
- Restrict access with a least-privilege IAM policy and an explicit-deny bucket policy.
- Encrypt data in transit and at rest.
- Enable versioning so changes and deletes are recoverable.
- Share files temporarily and securely.
- Record access for auditing.
- Verify every control with tests.

### In scope
S3 bucket settings, bucket policy, IAM policy, encryption, versioning, server access logging, pre-signed URLs, plus lifecycle, KMS, CloudTrail data events, Object Lock, replication and Access Analyzer in the extended design.

### Out of scope
VPC endpoints and network-level controls, Amazon Macie data discovery, S3 Access Points and Multi-Region Access Points, and cross-account sharing (see [Future Enhancements](#18-future-enhancements)).

---

## 6. Core S3 Security Concepts

| Concept | What it does |
|---|---|
| **Bucket / object** | A bucket is a container; objects are the files stored in it |
| **Block Public Access (BPA)** | Four switches that override public ACLs and public bucket policies, at account or bucket level |
| **Object Ownership** | With **ACLs disabled (bucket owner enforced)**, the bucket owner owns every object and access is controlled only by policies |
| **IAM (identity-based) policy** | Attached to a user, group or role; says what that identity may do |
| **Bucket (resource-based) policy** | Attached to the bucket; says who may access it, and can add explicit denies and conditions |
| **ACLs** | Legacy per-object permissions; disabled in this project |
| **Encryption in transit** | HTTPS/TLS; can be enforced with `aws:SecureTransport` |
| **SSE-S3** | S3 encrypts with keys it manages (AES-256); no extra cost or setup |
| **SSE-KMS** | Encryption with an AWS KMS key; adds key-level access control, rotation, and audit |
| **Versioning** | Keeps every version of an object; deletes add a *delete marker* |
| **Object Lock / MFA Delete** | Write-once-read-many retention, and MFA required to permanently delete |
| **Lifecycle rules** | Automatically transition or expire objects and old versions |
| **Pre-signed URL** | Temporary link signed with credentials that grants access to one object until it expires |
| **Server access logs / CloudTrail** | Record requests for auditing |
| **IAM Access Analyzer** | Finds buckets shared outside the account |

---

## 7. How S3 Decides Access

1. Requests are **denied by default**.
2. An **explicit `Deny`** in any applicable policy (IAM or bucket) always wins.
3. Within one account, access is granted if an IAM policy **or** the bucket policy allows it (and nothing denies it).
4. **Block Public Access** overrides any policy or ACL that would make the bucket public.
5. With SSE-KMS, the caller also needs permission to use the **KMS key**.

This is why the bucket policy uses `Deny` statements: they cannot be overridden by any `Allow`.

---

## 8. Architecture

```
                    Internet user / app
                            |
              +-------------+--------------+
              |   HTTPS only (TLS enforced) |   plain HTTP  -> denied by bucket policy
              +-------------+--------------+
                            |
        +-------------------v--------------------+
        |   AWS identity check (IAM + policies)  |
        |   - IAM policy: list / get / put only  |
        |   - Bucket policy: explicit denies     |
        |   - Block Public Access: ON            |
        +-------------------+--------------------+
                            |
                +-----------v------------+
                |  S3 bucket (private)   |
                |  - ACLs disabled       |
                |  - Default encryption  |
                |  - Versioning enabled  |
                +-----+------------+-----+
                      |            |
         access logs  |            | temporary sharing
                      v            v
            +-----------------+  Pre-signed URL (expires)
            | Log destination |
            +-----------------+
```

---

## Lab Implementation and Evidence

Implemented in a real AWS account in **ap-south-1 (Mumbai)**. Full steps: **[docs/LAB_WALKTHROUGH.md](docs/LAB_WALKTHROUGH.md)**. Policies used: [`policies/lab/`](policies/lab). Account IDs are redacted in the screenshots.

### What was built

| Control | Implementation |
|---|---|
| Private bucket | `my-project-vault-2026`, Block Public Access on |
| Access control | `S3ReadWriteOnlyPolicy` (IAM) and a bucket policy denying non-HTTPS requests |
| Encryption at rest | Default encryption SSE-S3 |
| Data protection | Versioning enabled |
| Auditing | Server access logging enabled |
| Secure sharing | Pre-signed URLs with a short expiry |

### 1. The bucket is private
Opening an object's URL without a signature returns `AccessDenied`, so the object is not publicly readable.

![Direct access denied](screenshots/01-private-bucket-direct-access-denied.png)

### 2. Bucket policy: HTTPS only
The policy denies all S3 actions when `aws:SecureTransport` is `false`. The console banner confirms that Block Public Access is turned on for the bucket.

![Bucket policy editor](screenshots/02-bucket-policy-deny-insecure-transport.png)

> Resource ARNs in a bucket policy must match the bucket name exactly (`my-project-vault-2026`). The capture above was taken in the editor before saving; the corrected, ready-to-use policy is [`policies/lab/bucket-policy-deny-insecure-transport.json`](policies/lab/bucket-policy-deny-insecure-transport.json).

### 3. Least-privilege IAM policy
Allows `s3:ListBucket`, `s3:GetObject` and `s3:PutObject` on this bucket only. No delete, no policy changes, no other buckets.

![IAM policy](screenshots/03-iam-policy-s3-read-write.png)

### 4. Encryption at rest
![Default encryption SSE-S3](screenshots/04-default-encryption-sse-s3.png)

### 5. Versioning
`project(AWS).txt` has two versions; the newest is marked as the current version. Older versions remain recoverable.

![Two object versions](screenshots/05-versioning-two-versions.png)

### 6. Server access logging
![Server access logging enabled](screenshots/06-server-access-logging.png)

> The lab sent logs to the data bucket itself. Best practice is a separate log bucket (see the extended design).

### 7. Temporary sharing with pre-signed URLs
The console creates a link that works for a chosen number of minutes. It opens while valid, then fails with `Request has expired`.

| Create the URL | Works within the time limit |
|---|---|
| ![Presigned dialog](screenshots/07-presigned-url-dialog.png) | ![Access works](screenshots/08-presigned-url-access-works.png) |

After expiry (`X-Amz-Expires=120` in this test):

![Expired presigned URL](screenshots/09-presigned-url-expired.png)

### Lab results summary

| Check | Result | Evidence |
|---|---|---|
| Object not publicly readable | Pass | Screenshot 01 |
| Block Public Access on | Pass | Screenshot 02 (console banner) |
| IAM policy limited to one bucket, no delete | Pass | Screenshot 03 |
| Default encryption enabled | Pass (SSE-S3) | Screenshot 04 |
| Versioning keeps previous versions | Pass | Screenshot 05 |
| Access logging enabled | Pass | Screenshot 06 |
| Pre-signed URL grants temporary access | Pass | Screenshots 07, 08 |
| Pre-signed URL expires | Pass | Screenshot 09 |
| HTTPS-only bucket policy saved and enforced | Policy authored; capture the saved policy and an HTTP test (`docs/TESTING.md`, test 3) | Pending |

---

## 10. Repository Structure

```
aws-s3-bucket-security/
├── README.md                              # This file
├── docs/
│   ├── LAB_WALKTHROUGH.md                 # The lab that was built, with screenshots
│   ├── STEP_BY_STEP_GUIDE.md              # Extended hardened Console guide
│   ├── TESTING.md                         # Test commands and expected results
│   └── SCREENSHOT_CHECKLIST.md
├── policies/
│   ├── lab/                               # Policies used in the lab
│   │   ├── S3ReadWriteOnlyPolicy.json
│   │   └── bucket-policy-deny-insecure-transport.json
│   ├── bucket-policy-secure.json          # Extended: TLS, TLS 1.2+, KMS-only uploads
│   ├── bucket-policy-protect-versions-optional.json
│   ├── bucket-policy-restrict-principals-optional.json
│   ├── iam-app-role-policy.json
│   ├── ec2-trust-policy.json
│   ├── log-bucket-policy.json
│   └── lifecycle-rule.json
├── scripts/
│   └── test-s3-security.sh                # Automated checks
├── screenshots/                           # Evidence images
├── terraform/                             # Optional: extended design as code
├── .gitignore
└── LICENSE
```

---

## 11. Extended Hardened Design

The lab covers the core controls. The extended design adds production-style hardening. Steps are in **[docs/STEP_BY_STEP_GUIDE.md](docs/STEP_BY_STEP_GUIDE.md)**.

| Area | Lab | Extended design |
|---|---|---|
| Encryption | SSE-S3 | SSE-KMS with a customer-managed, auto-rotating key and S3 Bucket Keys |
| Bucket policy | HTTPS only | HTTPS only, TLS 1.2+ only, uploads must request SSE-KMS |
| Access | One IAM policy | Dedicated role for apps (`AppS3SecureRole`) with KMS permissions, optional deny of version deletion, optional allow-list of principals |
| Lifecycle | None | Move to Standard-IA after 30 days, delete old versions after 30 days, clean up failed uploads |
| Logging | Same bucket | Separate log bucket plus CloudTrail S3 data events |
| Extras | | Object Lock, replication, IAM Access Analyzer |
| Automation | | Terraform and a test script |

Extended bucket policy statements ([`policies/bucket-policy-secure.json`](policies/bucket-policy-secure.json)):

| Statement | Effect |
|---|---|
| `DenyInsecureTransport` | Blocks any non-HTTPS request |
| `DenyOldTLSVersions` | Blocks TLS older than 1.2 |
| `DenyUploadsWithoutKMSEncryption` | Rejects uploads that do not request SSE-KMS (clients add `--sse aws:kms`) |

Optional Terraform in [`terraform/`](terraform): `terraform init`, `plan`, `apply` builds the extended bucket, KMS key, policies, lifecycle, logging, and app role.

---

## 12. Testing and Verification

| # | Test | Expected result |
|---|---|---|
| 1 | Open an object URL without a signature | `AccessDenied` |
| 2 | Try to add a public bucket policy | Rejected by Block Public Access |
| 3 | Upload over plain HTTP | `AccessDenied` (HTTPS required) |
| 4 | Upload without the encryption header (extended design) | `AccessDenied` |
| 5 | Upload with `--sse aws:kms` | Success |
| 6 | `head-object` on the uploaded file | Shows `aws:kms` (or `AES256` for SSE-S3) |
| 7 | Upload a second version of the same file | Two versions listed |
| 8 | Delete the file | A delete marker is added; earlier versions remain |
| 9 | Remove the delete marker | File restored |
| 10 | Open a pre-signed URL before and after expiry | Works, then `Request has expired` |
| 11 | Use the app role to delete an object or change the policy | `AccessDenied` |
| 12 | Check the log destination | Access log files present (delivery can take hours) |
| 13 | Check Access Analyzer | No public findings for the bucket |

Commands: [docs/TESTING.md](docs/TESTING.md). Automated checks: `BUCKET=... REGION=... KMS_KEY_ARN=... ./scripts/test-s3-security.sh`.

---

## 13. Monitoring and Maintenance

- Review IAM Access Analyzer findings and the S3 console's public-access indicators regularly.
- Review CloudTrail data events and access logs for unusual reads, deletes, or access from unknown sources.
- Keep Block Public Access on at the **account** level too.
- Re-check bucket policies and IAM policies when applications or teams change.
- Test restores from previous versions periodically.

---

## 14. Cost Considerations

- S3 is billed for storage, requests, and data transfer; versioning stores extra copies until lifecycle rules remove them.
- SSE-S3 has no extra charge. A customer-managed KMS key costs about 1 USD per month plus request charges.
- Server access logs are stored as objects and billed as storage.
- CloudTrail S3 data events are billed per event; delete the trail after the lab.
- Replication adds storage and transfer costs in the second region.

Prices change, so check current AWS pricing. Clean up lab resources when finished.

---

## 15. Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Bucket policy will not save | Resource ARN does not match the bucket name, or the policy is public while Block Public Access is on | Use the exact bucket name (including hyphens) and no public `Allow` |
| `AccessDenied` on upload | No encryption header (extended policy) or missing KMS permission | Add `--sse aws:kms`; give the role `kms:GenerateDataKey` and `kms:Decrypt` |
| Locked yourself out with a principal allow-list | Admin ARN missing from the condition | Use the root user to edit or delete the bucket policy |
| Pre-signed URL stops early | Console URLs end when the console session expires | Use the CLI/SDK for longer-lived links |
| No log files | Delivery is delayed or the log bucket policy is wrong | Wait a few hours; check the log bucket policy |
| Cannot delete a bucket | It still contains objects or versions | Use **Empty**, which removes all versions |

---

## 16. Limitations

- The lab uses SSE-S3; SSE-KMS and TLS 1.2+ enforcement are in the extended design.
- The lab delivered logs to the same bucket; a separate bucket is recommended.
- Pre-signed URLs cannot be revoked individually; they work until they expire.
- Server access logs are best-effort, not real-time.
- This project does not cover network controls (VPC endpoints), data classification (Macie), or cross-account access.

---

## 17. Best Practices Applied

- Keep buckets private and use Block Public Access
- Disable ACLs and control access with policies
- Grant least privilege on specific buckets and actions
- Enforce HTTPS with a bucket-policy `Deny`
- Encrypt at rest by default
- Enable versioning, and add lifecycle rules to control cost
- Share with expiring pre-signed URLs, never public links
- Log access and review it
- Keep policies in version control

---

## 18. Future Enhancements

- S3 Access Points and VPC endpoint policies for network-restricted access
- Amazon Macie to find sensitive data in buckets
- Object Lock in compliance mode for regulatory retention
- Cross-Region Replication for disaster recovery
- Event notifications to alert on policy changes or unusual access
- Cross-account access with explicit trust
- Account-wide guardrails with Service Control Policies

---

## 19. Learning Outcomes

- Explain how IAM policies, bucket policies, ACLs and Block Public Access interact
- Write a bucket policy with explicit `Deny` and conditions
- Choose between SSE-S3 and SSE-KMS
- Use versioning to recover from deletes and overwrites
- Share objects safely with pre-signed URLs
- Enable logging for auditing
- Verify security controls with repeatable tests

---

## 20. Glossary

| Term | Definition |
|---|---|
| **ARN** | Amazon Resource Name, the unique ID of an AWS resource |
| **BPA** | Block Public Access |
| **SSE** | Server-side encryption |
| **KMS** | AWS Key Management Service |
| **TLS** | Transport Layer Security (HTTPS) |
| **Delete marker** | Placeholder S3 adds when you delete a versioned object |
| **Pre-signed URL** | Temporary signed link to one object |
| **Least privilege** | Granting only the access needed |
| **Explicit deny** | A `Deny` statement that overrides every `Allow` |
| **Lifecycle rule** | Automatic transition or expiry of objects |

---

## 21. FAQ

**Why disable ACLs?** They are a legacy, per-object permission system that is easy to misconfigure. Policies are easier to review.

**Why use a bucket policy if IAM already controls access?** A bucket policy can add explicit denies, such as HTTPS-only, that apply to everyone no matter what IAM allows.

**Is a pre-signed URL secure?** Yes while private and short-lived. Anyone with the link can use it until it expires, so keep expiry short.

**SSE-S3 or SSE-KMS?** SSE-S3 is simplest. SSE-KMS adds key-level permissions, rotation, and audit trails, at some cost.

**Does versioning protect against ransomware?** It helps recover earlier versions, but deleting versions needs to be restricted (see the optional policy and Object Lock).

**Console or Terraform?** Console is best for learning; Terraform is best for repeatability. Use one method per bucket.

---

## 22. References

- [Security best practices for Amazon S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)
- [Blocking public access to S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-control-block-public-access.html)
- [Bucket policy examples](https://docs.aws.amazon.com/AmazonS3/latest/userguide/example-bucket-policies.html)
- [Protecting data with encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingEncryption.html)
- [Using versioning](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Versioning.html)
- [Sharing objects with pre-signed URLs](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ShareObjectPreSignedURL.html)
- [Server access logging](https://docs.aws.amazon.com/AmazonS3/latest/userguide/ServerLogs.html)

---

## 23. License

Released under the MIT License. See [LICENSE](LICENSE).
