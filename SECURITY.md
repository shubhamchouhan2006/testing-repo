# Security

## Reporting

Report a suspected vulnerability or a leaked secret straight to the repo owner (@devendra-suthar) and an org owner, in a direct message. Don't put the details in an issue, a PR or a shared channel.

## Secrets

- Secrets never go in the repo: not in code, `.env` files, tfvars, docs or tables. Shared secrets live in Zoho Vault; CI reads them from GitHub Actions secrets, and cloud access from Actions uses OIDC federation, not stored keys.
- `pre-commit install` once per clone. The gitleaks hook blocks a commit that contains a secret, and the `secret-scan` workflow checks every pull request and the long-lived branches.

## If a secret was committed

1. **Rotate or revoke it first**, at the provider. Once pushed, assume it's compromised, even in a private repo and even if the commit was removed.
2. Tell the repo owner and an org owner, saying which secret it was and when it was rotated.
3. Remove it from the code and load it from the vault or Actions secrets instead.
4. Only after the rotation is confirmed may a fingerprint go in `.gitleaksignore`. Suppressing the finding hides it; it doesn't fix anything.

## Baseline

This repo was created from `dhinex-io/platform-repo-template` with the org baseline (see `dhinex-io/ops-github`). The org is on GitHub Free, so branch protection and code-owner reviews are not enforced on private repos; the daily compliance job checks the baseline instead.
