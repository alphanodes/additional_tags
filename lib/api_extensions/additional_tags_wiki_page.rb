# frozen_string_literal: true

module ApiExtensions
  # Tags of a wiki page
  class AdditionalTagsWikiPage < Base
    node 'wiki/show', 'wiki_page', record: :@page

    def visible?(_page)
      AdditionalTags.setting? :active_wiki_tags
    end

    def add(api, page)
      api.array :tags do
        page.tags.each { |tag| api.tag id: tag.id, name: tag.name }
      end
    end
  end
end
