# frozen_string_literal: true

module SettingsTiles
  # The configuration of the tags, the tags of issues and wiki pages included
  class TagConfigurationTile < AdditionalTagsTile
    key :configuration
    label :label_tag_configuration

    setting :tags_sidebar, type: :enum, values: %w[none list cloud simple_cloud], default: 'none'
    setting :show_with_count, type: :boolean
    setting :tags_sort_by, type: :enum, values: %w[name count], default: 'name'
    setting :tags_sort_order, type: :enum, values: %w[asc desc], default: 'asc', label: :label_tags_sort_by
    setting :tags_suggestion_order, type: :enum, values: %w[name last_created count], default: 'name'
    setting :tags_color_theme, type: :enum, values: %w[0 1 a b c d], default: '1'
    setting :show_tags_after_queries, type: :boolean
    setting :active_issue_tags, type: :boolean
    setting :open_issues_only, type: :boolean
    setting :active_wiki_tags, type: :boolean
  end
end
