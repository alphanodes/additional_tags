# frozen_string_literal: true

require File.expand_path '../../test_helper', __FILE__

class SettingsControllerTest < AdditionalTags::ControllerTest
  def setup
    prepare_tests
    @request.session[:user_id] = 1
  end

  # The tag settings are extended settings, the plugin settings of Redmine are
  # no longer read
  def test_plugin_settings_lead_to_the_extended_settings
    get :plugin, params: { id: 'additional_tags' }

    assert_redirected_to '/admin/extended_settings?plugin=additional_tags'
  end
end
