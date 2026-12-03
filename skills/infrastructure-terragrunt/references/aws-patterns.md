# AWS Terragrunt patterns (generic)

Discover `infrastructure/aws/` in the target repo.

## Remote state

`root.hcl` often uses S3 backend:

- Bucket, region, encrypt, lock (e.g. `use_lockfile`)
- State key per stack: `path_relative_to_include()` pattern

Helper scripts (`s3-state.sh`, etc.) may exist — discover, do not assume.

## Typical stack types

| Stack | Purpose |
|-------|---------|
| Route53 | DNS zones / records |
| SES | Email identity, domain verification |
| Static website | S3 + CloudFront-style hosting |

Each uses toolkit module:

```hcl
source = "git::https://github.com/<org>/actionpit.git//terraform/modules/aws/<module>?ref=..."
```

## Dependencies

Route53 or SES may depend on verified domain state. Read `dependency` blocks in sibling stacks.

## Provider root

`application.hcl` or shared locals may set account-wide defaults — grep before adding stacks.

## Apply discipline

- Plan from leaf stacks after foundation
- Lock file per stack
- Module changes → toolkit first, then `ref` bump