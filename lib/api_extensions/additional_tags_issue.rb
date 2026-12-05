# frozen_string_literal: true

module ApiExtensions
  # Tags of an issue, in the issue and in the issue list
  class AdditionalTagsIssue < Base
    node 'issues/show', 'issue', record: :@issue
    node 'issues/index', 'issues/issue', records: :@issues

    def preload(issues)
      ActiveRecord::Associations::Preloader.new(records: issues, associations: :tags).call
    end

    def visible?(issue)
      AdditionalTags.setting?(:active_issue_tags) && User.current.allowed_to?(:view_issue_tags, issue.project)
    end

    def add(api, issue)
      api.array :tags do
        next if issue.tag_list.blank?

        # The tag list is sorted, the tags are not
        if issue.tags.present? && issue.tags.to_set(&:name) == issue.tag_list.to_set
          issue.tags.each { |tag| api.tag id: tag.id, name: tag.name }
        else
          # Tags not saved yet have no id
          issue.tag_list.each { |name| api.tag name: name }
        end
      end
    end
  end
end
