# frozen_string_literal: true

# The settings of additional_tags are extended settings now: takes over the
# values of the plugin settings of Redmine that differ from their default.
# Redmine migrates additional_tags before additionals: without the table of
# additionals yet, the takeover of additionals does it.
class ImportAdditionalTagsExtendedSettings < ActiveRecord::Migration[7.2]
  def up
    return unless table_exists? :additionals_settings

    AdditionalsSetting.import_plugin_settings 'additional_tags'
  end

  def down
    # The plugin settings of Redmine stay in place, nothing to restore
  end
end
