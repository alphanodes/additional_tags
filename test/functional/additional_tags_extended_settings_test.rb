# frozen_string_literal: true

require File.expand_path '../../test_helper', __FILE__

# The tiles of the tag settings on the page of extended settings: what applies
# to all tags under tags, the tags of an entity at its entity (additionals tests
# how the page stores them)
class AdditionalTagsExtendedSettingsTest < AdditionalTags::ControllerTest
  tests AdditionalsSettingsController

  def setup
    prepare_tests
    @request.session[:user_id] = 1
  end

  def test_tiles_by_topic
    get :index

    assert_response :success
    assert_select '.additionals-tiles-group', text: /#{I18n.t :label_settings_topic_tags}/ do
      %w[configuration manage_tags].each do |key|
        assert_select 'a.additionals-tile[href=?]', "/admin/extended_settings/additional_tags/#{key}"
      end
    end
  end

  def test_tiles_declare_their_fields
    assert_settings_tiles_declare_their_fields 'additional_tags'
  end

  def test_manage_tags_shows_the_tags_without_form
    get :show, params: { plugin_id: 'additional_tags', id: 'manage_tags' }

    assert_response :success
    assert_select 'input[type=submit]', 0
  end

  def test_issue_tags_are_read_as_saved
    patch :update, params: { plugin_id: 'additional_tags', id: 'configuration', settings: { active_issue_tags: '1' } }

    assert AdditionalTags.setting?(:active_issue_tags)
  end
end
