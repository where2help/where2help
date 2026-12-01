ActiveAdmin.register Event do
  include AdminConcerns::Views
  include AdminConcerns::ParanoidScopes
  include AdminConcerns::ParanoidFind

  menu priority: 4
  actions :all, except: [:new, :edit, :update]
  includes :shifts

  scope :pending
  scope :published

  filter :ngo
  filter :title
  filter :address
  filter :created_at
end
