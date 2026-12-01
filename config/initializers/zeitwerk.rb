# ActiveAdmin loads app/admin itself (config.load_paths in active_admin.rb);
# its files register resources and define no constants.
Rails.autoloaders.main.ignore(Rails.root.join("app/admin"))
