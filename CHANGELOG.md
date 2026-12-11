# Changelog

## 0.1.0 - Unreleased

- First release, extracted from EthicsPortal: `MockSamlIdp::IdentityProvider`
  signs SAML responses and publishes IdP metadata, `MockSamlIdp.parse_authn_request`
  reads a service provider's AuthnRequest, and `MockSamlIdp.keypair_path` keeps
  the signing key between restarts in development.
