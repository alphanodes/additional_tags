# frozen_string_literal: true

module ApiExtensions
  # Tags of the issue of a time entry, in the time entry and in the time entry list
  class AdditionalTagsTimeEntry < Base
    node 'timelog/show', 'time_entry', record: :@time_entry
    node 'timelog/index', 'time_entries/time_entry', records: :@entries

    def preload(time_entries)
      ActiveRecord::Associations::Preloader.new(records: time_entries, associations: { issue: :tags }).call
    end

    # A time entry may be visible on an issue that is not (private, other's issues)
    def visible?(time_entry)
      AdditionalTags.setting?(:active_issue_tags) &&
        User.current.allowed_to?(:view_issue_tags, time_entry.project) &&
        (time_entry.issue.nil? || time_entry.issue.visible?)
    end

    def add(api, time_entry)
      api.array :issue_tags do
        time_entry.issue_tags.each { |tag| api.tag id: tag.id, name: tag.name }
      end
    end
  end
end
