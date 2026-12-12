# Changelog

## Unreleased

- Document callback integration, test cases, local key handling, and private vulnerability reporting.

## [0.1.0](https://rubygems.org/gems/mock_saml_idp/versions/0.1.0)

- First release, extracted from EthicsPortal: `MockSamlIdp::IdentityProvider`
  signs SAML responses and publishes IdP metadata, `MockSamlIdp.parse_authn_request`
  reads a service provider's AuthnRequest, and `MockSamlIdp.keypair_path` keeps
  the signing key between restarts in development.
