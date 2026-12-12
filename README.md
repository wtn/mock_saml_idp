# mock_saml_idp

[![Gem version](https://img.shields.io/gem/v/mock_saml_idp)](https://rubygems.org/gems/mock_saml_idp)
[![Downloads](https://img.shields.io/gem/dt/mock_saml_idp)](https://rubygems.org/gems/mock_saml_idp)
[![CI](https://github.com/yshmarov/mock_saml_idp/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yshmarov/mock_saml_idp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](MIT-LICENSE)

**Exercise your real SAML sign-in flow in development and tests.** Generate a
signed SAML 2.0 response and pass it to the same callback your application
uses for SSO. Then assert what happens when the audience, destination,
request ID, expiry, or signing certificate is wrong.

Use it for service-provider integration tests and local SSO development.
Extracted from [EthicsPortal](https://ethicsportal.eu)'s SAML test suite.

## Install

Requires Ruby 3.2+ and uses `ruby-saml` for XML and SAML handling. It works in
plain Ruby and Rails. The identity provider permits `development` and `test`
environments.

```ruby
group :development, :test do
  gem "mock_saml_idp"
end
```

Then run `bundle install`.

## Send a signed response through your callback

Create an identity provider for your test. Configure your service provider to
trust the certificate returned by `idp.certificate_pem`, or import the XML
from `idp.metadata.to_s`.

```ruby
idp = MockSamlIdp::IdentityProvider.new(
  entity_id: "https://idp.example.test/entity",
  sso_url: "https://idp.example.test/sso"
)

# These values come from your service provider's sign-in flow.
response = idp.sign_in(
  email: "alice@example.test",
  name: "Alice",
  acs_url: "https://app.example.test/auth/saml/callback",
  sp_entity_id: "https://app.example.test/auth/saml/metadata",
  in_response_to: authn_request_id
)

post "/auth/saml/callback", params: { SAMLResponse: response }
```

In a Rails integration test, start the sign-in flow first so your callback
receives the original session state. Use
`MockSamlIdp.parse_authn_request(encoded_request)` to read the request ID,
callback URL, and issuer from the SAML request. The gem supports both deflated
Redirect-binding and plain POST-binding requests.

For browser testing, mount the HTTP endpoints in your development app. Use
`metadata` for the metadata response and `sign_in` to build the form payload
that posts to your local callback.

## What to test

| Test case | Response option |
| --- | --- |
| Wrong service provider | `audience:` |
| Wrong callback URL | `destination:` or `recipient:` |
| Wrong identity provider | `issuer:` or `assertion_issuer:` |
| Wrong request ID | `in_response_to:` or `subject_in_response_to:` |
| Expired or premature assertion | `not_before:`, `not_on_or_after:` |
| Missing assertion signature | `sign_assertion: false` |
| Signed response envelope | `sign_response: true` |
| Certificate rotation or an untrusted key | `signing_keypair:` |
| Custom claim mapping | `attributes: { groups: %w[engineering support] }` |

A test should assert the service provider's result, such as a session created
for the expected test user or an invalid response rejected by the callback.
The [gem's integration tests](https://github.com/yshmarov/mock_saml_idp/blob/main/test/identity_provider_test.rb)
exercise the validator with these cases.

## Keep a local certificate across restarts

Each process generates a throwaway keypair by default. In development, persist
it so your service provider can keep using the same certificate:

```ruby
# config/initializers/mock_saml_idp.rb
MockSamlIdp.keypair_path = Rails.root.join("tmp/mock_saml_idp.pem") if Rails.env.development?
```

Use test identities and a private, ignored path for the key. See
[Security](SECURITY.md) for the development boundary and private reporting,
and the [changelog](CHANGELOG.md) for release history.

## Development

```bash
bundle install
bundle exec rake test
bundle exec rubocop
```

## License

[MIT](MIT-LICENSE). Maintained by [Yaroslav Shmarov](https://github.com/yshmarov).
