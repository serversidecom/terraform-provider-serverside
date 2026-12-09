# Releasing

A release is a `v*` tag. Pushing one runs [the release workflow](.github/workflows/release.yml): it runs the tests, then GoReleaser ([.goreleaser.yml](.goreleaser.yml)) builds a zip per platform and writes `terraform-provider-serverside_<version>_SHA256SUMS`, a detached GPG signature of it (`..._SHA256SUMS.sig`) and `..._manifest.json` from [terraform-registry-manifest.json](terraform-registry-manifest.json), and attaches them all to a GitHub release. Both registries read those assets and check the signature against the public key they hold for `serversidecom`.

Published versions cannot be changed or replaced on either registry. A broken release is fixed by releasing a new version.

## Before each release

Regenerate the provider docs when a schema description or an example changed, and commit the result. The Registry shows the `docs/` directory as it was at the tagged commit.

```sh
go run github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs@v0.25.0 generate --provider-name serverside
```

The pages come from the schema descriptions in `internal/provider`, the examples under `examples/provider`, `examples/resources` and `examples/data-sources`, and the index template in `templates/index.md.tmpl`. Only registered resources and data sources get a page, so the firewall group resources stay out until they are registered.

## First release

These steps need an owner of the `serversidecom` GitHub organization. Do them in this order: the Terraform Registry will only add a provider that already has a release on GitHub.

### 1. Create the signing key and add it to the repository

The Terraform Registry accepts RSA and DSA keys but not the ECC keys that current GnuPG makes by default, so ask for RSA explicitly. OpenTofu refuses a key that has expired, so either give it no expiry or renew it in time.

```sh
brew install gnupg
gpg --quick-generate-key "Serverside.com Terraform provider <address>" rsa4096 sign never
gpg --list-secret-keys --keyid-format long
```

Set a passphrase when GnuPG asks for one. Then store the private key and the passphrase as repository secrets, using the fingerprint the last command printed:

```sh
gpg --armor --export-secret-keys <fingerprint> | gh secret set GPG_PRIVATE_KEY --repo serversidecom/terraform-provider-serverside
gh secret set PASSPHRASE --repo serversidecom/terraform-provider-serverside
```

Keep a backup of the private key outside this machine. Every future release has to be signed by this key or by another key added to both registries.

### 2. Add the public key to the Terraform Registry

```sh
gpg --armor --export <fingerprint>
```

Sign in to [registry.terraform.io](https://registry.terraform.io) with GitHub, open [Signing Keys](https://registry.terraform.io/settings/gpg-keys), choose the `serversidecom` namespace and paste the key. Adding a key to an organization namespace needs admin rights in that organization. If the organization restricts third-party OAuth apps, approve the Terraform Registry app in the organization's settings first.

### 3. Push the first tag

The tagged version is frozen once a registry has it, so settle two things first. The repository has no `LICENSE` file yet: neither registry asks for one, but without it nobody else has the right to use the code. The repository's GitHub description still mentions firewall groups, which the provider does not register yet.

```sh
git tag v0.1.0
git push origin v0.1.0
```

### 4. Check the release before either registry sees it

Wait for the Release workflow to finish, then open the release on GitHub. It should have 13 zips, `terraform-provider-serverside_0.1.0_SHA256SUMS`, `terraform-provider-serverside_0.1.0_SHA256SUMS.sig` and `terraform-provider-serverside_0.1.0_manifest.json`, and it should not be a draft. If anything is missing, fix it and release `v0.1.1` rather than adding the provider with a broken first version.

### 5. Publish on the Terraform Registry

On the Registry choose Publish, then Provider ([registry.terraform.io/publish/provider](https://registry.terraform.io/publish/provider)), and pick the `serversidecom` organization and the `terraform-provider-serverside` repository. The Registry adds a webhook to the repository, and every later release reaches it through that webhook. If a release does not show up, delete the Registry's webhook on the repository and press Resync on the provider's settings page on the Registry.

The provider is then at [registry.terraform.io/providers/serversidecom/serverside/latest](https://registry.terraform.io/providers/serversidecom/serverside/latest).

### 6. Submit the provider to the OpenTofu Registry

OpenTofu takes submissions only through the GitHub issue forms in [opentofu/registry](https://github.com/opentofu/registry). Issues opened with `gh` or the API are closed, so use the browser. Its automation checks each issue and opens the pull request itself.

1. Make your membership of `serversidecom` public ([GitHub's steps](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-your-membership-in-organizations/publicizing-or-hiding-organization-membership)). The key form checks it.
2. Submit the public key with [Submit new Provider Signing Key](https://github.com/opentofu/registry/issues/new?template=provider_key.yml): namespace `serversidecom`, provider name `serverside` (or leave it empty to use the key for the whole organization), and the armored key from step 2.
3. Submit the provider with [Submit new Provider](https://github.com/opentofu/registry/issues/new?template=provider.yml): repository `serversidecom/terraform-provider-serverside`.

Once both pull requests are merged, new versions are picked up without further steps. OpenTofu's procedures say to allow up to 30 minutes before treating a missing version as a problem.

## Later releases

1. Regenerate the docs if anything changed (see above) and commit.
2. Tag and push: `git tag v0.2.0 && git push origin v0.2.0`.
3. Check the release assets as in step 4.

Use a hyphen for prereleases (`v0.2.0-rc.1`). The registries list them, but Terraform and OpenTofu only install one when a configuration asks for it explicitly.
