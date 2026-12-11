# frozen_string_literal: true

require_relative "lib/mock_saml_idp/version"

Gem::Specification.new do |spec|
  spec.name = "mock_saml_idp"
  spec.version = MockSamlIdp::VERSION
  spec.authors = ["Yaroslav Shmarov"]
  spec.email = ["yashm@outlook.com"]

  spec.summary = "A SAML identity provider for development and tests that signs real assertions."
  spec.description = <<~DESCRIPTION
    Test SAML single sign-on against the real protocol instead of OmniAuth's
    test mode. MockSamlIdp mints genuinely signed SAML responses from a
    throwaway keypair, so your service provider's validation of signature,
    digest, audience, conditions, destination and InResponseTo actually runs.
    Every part of the response can be overridden to produce the malformed
    input your negative tests need. Refuses to run outside development and
    test. In production use at EthicsPortal.
  DESCRIPTION
  spec.homepage = "https://github.com/yshmarov/mock_saml_idp"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "#{spec.homepage}/tree/main"
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "#{spec.homepage}#readme"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*", "CHANGELOG.md", "MIT-LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "base64"
  # ruby-saml requires logger without declaring it, and Ruby 4 no longer ships it by default.
  spec.add_dependency "logger"
  spec.add_dependency "ruby-saml", "~> 1.17"
end
