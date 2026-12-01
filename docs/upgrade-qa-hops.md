# Upgrade QA log per hop

Each hop reruns the design D12 checklist with the same Playwright script used
for `docs/upgrade-qa-baseline.md` (fresh `db:setup db:populate`, development
env in Docker, letter_opener). Only differences from the baseline are listed.

## Rails 6.0 / Ruby 2.7.8 (D12 items 1 to 3, plus 4 and 5)

All steps match the baseline, no JS errors. Found and fixed during the pass:

- Development boot failed: `bullet` 5.7 rejects Rails 6. Dev-group gems bumped
  (bullet pinned `< 8` until Rails 8, web-console 4, better_errors 2.10,
  letter_opener 1.10, binding_of_caller 1.0).
- Devise mails lost the app mailer layout (no inlined CSS, no header) because
  `Devise::Mailer.layout` ran in an initializer and the class is reloaded under
  Zeitwerk. Moved into `to_prepare`; `spec/mailers/devise_mailer_spec.rb`
  guards it.
