# frozen_string_literal: true

require File.expand_path '../../../test_helper', __FILE__

module ApiTest
  class IssuesTest < AdditionalTags::ApiTest
    def setup
      super
      prepare_tests
    end

    def test_get_issues_xml_should_contain_metadata
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        get '/issues.xml', headers: credentials('jsmith')

        assert_select 'issues[type=array][total_count][limit="25"][offset="0"]'
      end
    end

    def test_get_issues_with_the_tags_of_every_issue
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        json, xml = api_get_json_and_xml '/issues', params: { issue_id: '1,4,5', sort: 'id' }, headers: credentials('admin')

        expected = [1, 4, 5].map { |id| Issue.find(id).tags.map(&:name).sort! }

        assert_equal(expected, json['issues'].map { |issue| issue['tags'].pluck('name').sort! })
        assert_equal(expected, xml.xpath('/issues/issue').map { |issue| issue.xpath('tags/tag/@name').map(&:text).sort! })
      end
    end

    def test_get_issues_with_the_ids_of_tags_added_out_of_alphabetical_order
      issue = issues :issues_002
      %w[zebra apple].each do |name|
        issue.reload.tag_list.add name
        issue.save!
      end

      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        get '/issues.json', params: { issue_id: issue.id }, headers: credentials('admin')
      end

      tags = response.parsed_body['issues'].first['tags']

      assert_equal(issue.tags.map(&:id).sort!, tags.pluck('id').sort!)
    end

    def test_get_issues_with_tags_only_in_projects_with_the_permission
      Role.find(2).remove_permission! :view_issue_tags

      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        get '/issues.json', params: { issue_id: '1,4', sort: 'id' }, headers: credentials('jsmith')
      end

      # Issue 4 is in project 2, where jsmith is developer (role 2)
      assert_equal({ 1 => true, 4 => false }, response.parsed_body['issues'].to_h { |issue| [issue['id'], issue.key?('tags')] })
    end

    def test_get_issues_loads_the_tags_independent_of_the_number_of_issues
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        # Tags of records linked to the issues are loaded by the plugins of these records
        issue_tags = /taggable_type[`"]? = 'Issue'/
        few = count_sql_queries(matching: issue_tags) { get '/issues.json?issue_id=1,3', headers: credentials('admin') }

        assert_equal few, count_sql_queries(matching: issue_tags) {
          get '/issues.json?issue_id=1,3,4,5,6,7,8', headers: credentials('admin')
        }
      end
    end

    def test_get_issue_xml_with_tags
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        get '/issues/1.xml', headers: credentials('jsmith')

        assert_select 'issue>tags'
        assert_select 'issue>tags', child: { tag: 'id', content: 'Four' }
      end
    end

    def test_get_issue_xml_without_tags_if_issue_tags_disabled
      with_plugin_settings 'additional_tags', active_issue_tags: 0 do
        get '/issues/1.xml', headers: credentials('jsmith')

        assert_select 'issue>tags', count: 0
      end
    end

    def test_post_issues_json_should_create_an_issue_with_the_tags
      payload = <<~JSON
        {
          "issue": {
            "project_id": "1",
            "tracker_id": "2",
            "status_id": "3",
            "subject": "API test",
            "tag_list": "cat, dog, mouse"
          }
        }
      JSON

      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        assert_difference 'Issue.count' do
          post '/issues.json',
               params: payload,
               headers: { 'CONTENT_TYPE' => 'application/json' }.merge(credentials('jsmith'))
        end

        issue = Issue.order(id: :desc).first

        assert_equal 1, issue.project_id
        assert_equal 'API test', issue.subject
        assert_sorted_equal %w[cat dog mouse], issue.tags.map(&:name)
      end
    end

    def test_put_issue_xml_with_tags
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        assert_difference 'Journal.count' do
          put '/issues/6.xml',
              params: { issue: { subject: 'API update',
                                 tag_list: 'cat, dog, mouse' } },
              headers: credentials('jsmith')

          assert_response :success
        end
        issue = Issue.find 6

        assert_equal 'API update', issue.subject
        assert_sorted_equal %w[cat dog mouse], issue.tags.map(&:name)
      end
    end

    def test_put_issue_xml_with_existing_tags
      with_plugin_settings 'additional_tags', active_issue_tags: 1 do
        assert_difference 'Journal.count' do
          put '/issues/1.xml',
              params: { issue: { subject: 'API update',
                                 tag_list: 'cat, dog, mouse' } },
              headers: credentials('jsmith')
        end
        issue = Issue.find 1

        assert_equal 'API update', issue.subject
        assert_sorted_equal %w[cat dog mouse], issue.tags.map(&:name)
      end
    end
  end
end
