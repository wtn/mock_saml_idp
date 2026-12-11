# MockSamlIdp

A SAML 2.0 identity provider for development and tests. It signs real
assertions, so your service provider's real validation runs against them.

OmniAuth's test mode skips the SAML protocol entirely: a test that passes there
proves nothing about signatures, audiences, time conditions or `InResponseTo`.
MockSamlIdp mints genuinely signed responses from a throwaway keypair, and every
part of the response is a keyword you can override, which gives your negative
tests the malformed input they need.

It refuses to run outside the `development` and `test` environments.

## Installation

```ruby
group :development, :test do
  gem "mock_saml_idp"
end
```

## Usage

Point your service provider at the mock IdP's entity id, sign-on URL and
certificate:

```ruby
idp = MockSamlIdp::IdentityProvider.new(
  entity_id: "https://idp.example.com/entity",
  sso_url: "https://idp.example.com/sso"
)

idp.certificate_pem # paste into your SAML settings
idp.metadata.to_s   # or import this XML
```

Then sign someone in. `sign_in` returns a base64 `SAMLResponse`, ready to POST
to your assertion consumer service:

```ruby
saml_response = idp.sign_in(
  email: "alice@example.com",
  name: "Alice",
  attributes: { groups: %w[admins staff] },
  acs_url: "https://app.example.com/auth/saml/callback",
  sp_entity_id: "https://app.example.com/auth/saml/metadata",
  in_response_to: authn_request_id
)

post "/auth/saml/callback", params: { SAMLResponse: saml_response }
```

To answer the AuthnRequest your app sent, read it first:

```ruby
MockSamlIdp.parse_authn_request(params[:SAMLRequest])
# => { id: "_abc…", acs_url: "https://app.example.com/auth/saml/callback",
#      issuer: "https://app.example.com/auth/saml/metadata" }
```

### Sending a badly behaved response

Every keyword that shapes the response can be overridden:

| Keyword | Default | Test it for |
| --- | --- | --- |
| `audience` | `sp_entity_id` | an assertion minted for another service provider |
| `destination`, `recipient` | `acs_url` | a response addressed elsewhere |
| `issuer`, `assertion_issuer` | the IdP's `entity_id` | an impostor IdP |
| `in_response_to`, `subject_in_response_to` | the request id | answering another request, or an unsolicited response |
| `not_before`, `not_on_or_after` | 5 minutes either side of now | expired and not-yet-valid assertions |
| `status` | `Success` | a failed sign-in |
| `nameid_format` | email address | unexpected NameID formats |
| `sign_assertion`, `sign_response` | `true`, `false` | unsigned assertions and envelope-only signatures |
| `signing_keypair` | the IdP's own keypair | untrusted keys and certificate rotation |

```ruby
# An assertion signed by a key your app doesn't trust
idp.sign_in(**valid, signing_keypair: MockSamlIdp.generate_keypair)

# The signed identity rewritten after signing
Base64.strict_encode64(Base64.decode64(idp.sign_in(**valid)).sub("alice@", "mallory@"))
```

### Keeping the key between restarts

By default each process generates a new keypair, so a connection you configured
by hand stops working after a restart. In development, keep it on disk:

```ruby
# config/initializers/mock_saml_idp.rb
MockSamlIdp.keypair_path = Rails.root.join("tmp/mock_saml_idp.pem") if Rails.env.development?
```

## Development

```bash
bundle install
bundle exec rake test
bundle exec rubocop
```

## License

MIT. Extracted from [EthicsPortal](https://ethicsportal.eu).
