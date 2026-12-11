# frozen_string_literal: true

module SettingsTiles
  # The tiles of Additional Tags
  class AdditionalTagsTile < Base
    icon 'tags', plugin: 'additionals'
    topic :tags

    abstract!
  end
end
