# Releasing

A release is a `v*` tag. Pushing one runs [the release workflow](.github/workflows/release.yml): it runs the tests, then GoReleaser ([.goreleaser.yml](.goreleaser.yml)) builds a zip per platform and writes `terraform-provider-serverside_<version>_SHA256SUMS`, a detached GPG signature of it (`..._SHA256SUMS.sig`) and `..._manifest.json` from [terraform-registry-manifest.json](terraform-registry-manifest.json), and attaches them all to a GitHub release. Both registries read those assets and check the signature against the public key they hold for `serversidecom`.

Published versions cannot be changed or replaced on either registry. A broken release is fixed by releasing a new version.

## Before each release

Regenerate the provider docs when a schema description or an example changed, and commit the result. The Registry shows the `docs/` directory as it was at the tagged commit.

```sh
go run github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs@v0.25.0 generate --provider-name serverside
```

The pages come from the schema descriptions in `internal/provider`, the examples under `examples/provider`, `examples/resources` and `examples/data-sources`, and the index template in `templates/index.md.tmpl`. Only registered resources and data sources get a page, so the firewall group resources stay out until they are registered.

## Where it is published

- Terraform Registry: [registry.terraform.io/providers/serversidecom/serverside](https://registry.terraform.io/providers/serversidecom/serverside/latest), first published with v0.1.0 on 2026-12-09.
- OpenTofu Registry: [search.opentofu.org/provider/serversidecom/serverside](https://search.opentofu.org/provider/serversidecom/serverside), added through [opentofu/registry#7014](https://github.com/opentofu/registry/pull/7014).

Both pick up a new GitHub release on their own: the Terraform Registry through a webhook on this repository, OpenTofu on its next scan (allow up to 30 minutes).

## Signing key

Releases are signed with the RSA 4096 key `962A01077BE5B433C85537EECD4DF152DB47D3B2` ("Serverside.com Terraform provider", no expiry). Its private key is the `GPG_PRIVATE_KEY` repository secret. It has no passphrase, so there is no `PASSPHRASE` secret; the workflow passes an empty one. The public key is registered with:

- the Terraform Registry, on the `serversidecom` namespace under [Signing Keys](https://registry.terraform.io/settings/gpg-keys);
- OpenTofu, for `serversidecom/serverside`, through [opentofu/registry#7013](https://github.com/opentofu/registry/pull/7013).

A copy of the key was made in Jesse's local GnuPG keyring. Keep a backup of it outside that machine: a secret cannot be read back from GitHub.

To replace the key, make a new RSA key (the Terraform Registry rejects the ECC keys GnuPG makes by default), add its public half to both registries first, then replace the secret:

```sh
gpg --quick-generate-key "Serverside.com Terraform provider" rsa4096 sign never
gpg --armor --export <fingerprint>
gpg --armor --export-secret-keys <fingerprint> | gh secret set GPG_PRIVATE_KEY --repo serversidecom/terraform-provider-serverside
```

OpenTofu takes a new key only through its [Submit new Provider Signing Key](https://github.com/opentofu/registry/issues/new?template=provider_key.yml) issue form in the browser (issues opened with `gh` or the API are closed), and it checks that the submitter's membership of `serversidecom` is public.

## Terraform Registry access

The provider was published with the Registry's legacy GitHub sign-in ([registry.terraform.io/sign-in/legacy](https://registry.terraform.io/sign-in/legacy)). That sign-in authorizes the Terraform Registry GitHub app, which also has to be granted access to the `serversidecom` organization under [the app's settings](https://github.com/settings/connections/applications/2737ce6faf9d05912132) before the namespace shows up. HashiCorp marks this sign-in as deprecated in favour of HCP Terraform [public namespaces](https://developer.hashicorp.com/terraform/cloud-docs/users-teams-organizations/organizations/public-namespace), where the `serversidecom` GitHub organization is linked to an HCP Terraform organization. Moving there is needed only once the legacy sign-in stops working; publishing new versions does not need a sign-in at all.

If a release does not show up on the Registry, delete the Registry's webhook on this repository and press Resync on the provider's settings page.

## Releasing a new version

1. Regenerate the docs if anything changed (see above) and commit.
2. Tag and push: `git tag v0.2.0 && git push origin v0.2.0`.
3. When the Release workflow has finished, check the GitHub release: 13 zips, `terraform-provider-serverside_0.2.0_SHA256SUMS`, `..._SHA256SUMS.sig` and `..._manifest.json`, and not a draft.
4. Check that the version appears on both registries.

Use a hyphen for prereleases (`v0.2.0-rc.1`). The registries list them, but Terraform and OpenTofu only install one when a configuration asks for it explicitly.
