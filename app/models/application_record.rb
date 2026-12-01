class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  # Ransack 4 requires an allowlist. Ransack is only used by the admin
  # interface (filters and sortable columns), which is restricted to
  # administrators, so everything except credentials and tokens stays
  # searchable as before.
  RANSACK_EXCLUDED_ATTRIBUTES = %w[
    encrypted_password reset_password_token confirmation_token unlock_token
  ].freeze

  def self.ransackable_attributes(_auth_object = nil)
    column_names - RANSACK_EXCLUDED_ATTRIBUTES
  end

  def self.ransackable_associations(_auth_object = nil)
    reflect_on_all_associations.map { |association| association.name.to_s }
  end
end
