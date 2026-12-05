# frozen_string_literal: true

require File.expand_path '../../../test_helper', __FILE__

module ApiTest
  class WikiPagesTest < AdditionalTags::ApiTest
    def setup
      super
      prepare_tests
    end

    def test_get_wiki_page_with_tags
      page = wiki_pages :wiki_pages_001

      with_plugin_settings 'additional_tags', active_wiki_tags: 1 do
        json, xml = api_get_json_and_xml '/projects/ecookbook/wiki/CookBook_documentation', headers: credentials('admin')

        expected = page.tags.map(&:name).sort!

        assert_predicate expected, :any?
        assert_equal expected, json['wiki_page']['tags'].pluck('name').sort!
        assert_equal expected, xml.xpath('/wiki_page/tags/tag/@name').map(&:text).sort!
      end
    end

    def test_get_wiki_page_without_tags_if_wiki_tags_disabled
      with_plugin_settings 'additional_tags', active_wiki_tags: 0 do
        get '/projects/ecookbook/wiki/CookBook_documentation.json', headers: credentials('admin')
      end

      assert_not response.parsed_body['wiki_page'].key?('tags')
    end
  end
end
