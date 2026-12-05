# frozen_string_literal: true

module AdditionalTagsIssuesHelper
  def sidebar_tags
    # we do not want tags on issue import
    return if controller_name == 'imports'

    unless @sidebar_tags
      @sidebar_tags = []
      if AdditionalTags.show_sidebar_tags?
        @sidebar_tags = Issue.available_tags project: @project,
                                             open_issues_only: AdditionalTags.setting?(:open_issues_only)
      end
    end
    @sidebar_tags.to_a
  end

  def render_sidebar_tags
    options = { filter: AdditionalTags.setting?(:open_issues_only) ? { field: :status_id, operator: 'o' } : nil,
                project: @project }

    options[:tag_action] = 'show' if %w[gantts calendars].include? controller_name
    render_tags_list sidebar_tags, **options
  end
end
