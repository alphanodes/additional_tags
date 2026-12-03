# frozen_string_literal: true

class AdditionalTagsController < ApplicationController
  before_action :require_admin, except: :index
  before_action :find_tag, only: %i[edit update]
  before_action :bulk_find_tags, only: %i[context_menu merge destroy]
  before_action :find_tag_project, only: :index
  before_action :set_tag_list_path

  helper :additional_tags_issues
  include AdditionalTagsHelper

  accept_api_auth :index

  # used by api calls
  def index
    # The tags of the page are on the admin tag management
    return redirect_to @tag_list_path unless api_request?

    tag_type = additional_tag_types.find { |name, _type| name.to_s == params[:type] }&.last if params[:type].present?
    return render_invalid_tag_type if tag_type.nil?
    return deny_access unless User.current.admin? || tag_type[:respects_visibility]

    @tags = tag_type[:klass].available_tags(project: @project).to_a
    @count = @tags.count
    @tag_type = tag_type[:klass].name

    respond_to do |format|
      format.api
    end
  end

  def edit; end

  def update
    @tag.name = params[:tag][:name] if params[:tag]
    if @tag.save
      flash[:notice] = flash_msg :update
      respond_to do |format|
        format.html do
          redirect_to @tag_list_path
        end
        format.xml
      end
    else
      respond_to do |format|
        format.html { render :edit }
      end
    end
  end

  def destroy
    @tags.each do |tag|
      tag.reload.destroy!
    rescue ::ActiveRecord::RecordNotFound, ::ActiveRecord::RecordNotDestroyed
      Rails.logger.warn "Tag #{tag} could not be deleted"
    end
    redirect_back_or_default @tag_list_path
  end

  def context_menu
    @tag = @tags.first if @tags.length == 1
    @back = back_url
    render layout: false
  end

  def merge
    return unless request.post? &&
                  params[:tag].present? &&
                  params[:tag][:name].present?

    AdditionalTag.merge params[:tag][:name], @tags
    redirect_to @tag_list_path
  end

  private

  # A missing or unknown type is a client error, not a server error: respond
  # with 422 for both html and api instead of raising an unhandled exception.
  def render_invalid_tag_type
    message = 'Tag type is not provided or not supported'
    respond_to do |format|
      format.html { render_error message:, status: 422 }
      format.api { render_api_errors message }
    end
  end

  # Limits the list to the tags of a project and its subprojects (as configured)
  def find_tag_project
    return if params[:project_id].blank?

    # Project.find takes the identifier as well, a relation does not
    @project = Project.find params[:project_id]
    render_404 unless @project.visible?
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def set_tag_list_path
    @tag_list_path = plugin_settings_path id: 'additional_tags', tab: 'manage_tags'
  end

  def bulk_find_tags
    @tags = AdditionalTag.joins("LEFT JOIN #{ActiveRecord::Base.connection.quote_table_name AdditionalTagging.table_name}" \
                                " ON #{ActiveRecord::Base.connection.quote_table_name AdditionalTagging.table_name}.tag_id =" \
                                " #{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.id ")
                         .select("#{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.id," \
                                 "#{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.name," \
                                 "#{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.taggings_count," \
                                 " COUNT(DISTINCT #{AdditionalTagging.table_name}.taggable_id) AS count")
                         .where(id: params[:id] ? [params[:id]] : params[:ids])
                         .group("#{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.id" \
                                ", #{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.name" \
                                ", #{ActiveRecord::Base.connection.quote_table_name AdditionalTag.table_name}.taggings_count")

    raise ActiveRecord::RecordNotFound if @tags.empty?
  end

  def find_tag
    @tag = AdditionalTag.find params[:id]
  rescue ActiveRecord::RecordNotFound
    render_404
  end
end
