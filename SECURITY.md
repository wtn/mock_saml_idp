# Security policy

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/yshmarov/mock_saml_idp/security/advisories/new)
or email the [maintainer](mailto:yashm@outlook.com). Include the gem version,
environment, impact, and a reproduction with synthetic data. Keep security
reports in the private channel and omit credentials, customer files, and
production data.

## Security boundary

- Use the gem in development and tests with synthetic identities, test service
  providers, and throwaway keys. Bundle it in the development and test groups
  and mount any mock HTTP endpoints only in those environments.
- The identity provider permits the `development` and `test` environment names.
  Plain Ruby uses `RAILS_ENV`, `RACK_ENV`, or `APP_ENV` and defaults to
  `development`. Keep the gem and any mock certificate outside production
  service-provider trust settings.
- A configured keypair path stores a private signing key and certificate.
  Keep it outside version control and restrict access to the local test user.
