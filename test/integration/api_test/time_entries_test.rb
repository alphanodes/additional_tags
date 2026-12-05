# frozen_string_literal: true

require File.expand_path '../../../test_helper', __FILE__

module ApiTest
  class TimeEntriesTest < AdditionalTags::ApiTest
    def setup
      super
      prepare_tests
    end

    def test_get_time_entries_with_the_tags_of_their_issues
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        json, xml = api_get_json_and_xml '/time_entries', params: { limit: 100 }, headers: credentials('admin')

        expected = TimeEntry.where(id: json['time_entries'].pluck('id')).to_h { |entry| [entry.id, entry.issue_tags.map(&:id).sort!] }

        assert(expected.values.any?(&:any?), 'Time entries of tagged issues (fixtures)')
        assert_equal(expected, json['time_entries'].to_h { |entry| [entry['id'], entry['issue_tags'].pluck('id').sort!] })
        assert_equal expected[1], xml.xpath('/time_entries/time_entry[id=1]/issue_tags/tag/@id').map { |id| id.text.to_i }.sort!
      end
    end

    def test_get_time_entries_loads_the_tags_independent_of_the_number_of_time_entries
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        # The longer list covers more projects (time_entries.yml), each with its modules
        issue_tags = /taggable_type[`"]? = 'Issue'|FROM [`"]?enabled_modules/
        few = count_sql_queries(matching: issue_tags) { get '/time_entries.json?limit=2', headers: credentials('admin') }

        assert_equal few, count_sql_queries(matching: issue_tags) { get '/time_entries.json?limit=8', headers: credentials('admin') }
      end
    end

    def test_get_time_entries_without_the_tags_of_issues_the_user_may_not_see
      issue = issues :issues_001
      issue.update_column :is_private, true
      entry = TimeEntry.where(issue_id: issue.id).first

      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        # dlopper (developer in project 1) sees the time entries, not private issues of others
        get "/time_entries/#{entry.id}.json", headers: credentials('dlopper', 'foo')
      end

      assert_response :success
      assert_not issue.visible?(users(:users_003))
      assert_not response.parsed_body['time_entry'].key?('issue_tags')
    end
  end
end
