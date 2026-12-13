# Changelog

## [1.0.0](https://rubygems.org/gems/mock_saml_idp/versions/1.0.0)

- First stable release, with the same API as 0.1.0. From now on, a breaking
  change comes only in a major version.
- Document callback integration, test cases, local key handling, and private vulnerability reporting.

## [0.1.0](https://rubygems.org/gems/mock_saml_idp/versions/0.1.0)

- First release, extracted from EthicsPortal: `MockSamlIdp::IdentityProvider`
  signs SAML responses and publishes IdP metadata, `MockSamlIdp.parse_authn_request`
  reads a service provider's AuthnRequest, and `MockSamlIdp.keypair_path` keeps
  the signing key between restarts in development.
