module ApplicationHelper
  # form_for with the Bootstrap 3 builder that replaced formtastic-bootstrap.
  # Keeps formtastic's form classes ("formtastic user") for the existing CSS.
  def bootstrap_form_for(record, options = {}, &block)
    object = record.is_a?(Array) ? record.last : record
    html = options.fetch(:html, {}).dup
    html[:class] = [html[:class], "formtastic", (options[:as] || object.model_name.param_key).to_s.singularize].compact.join(" ")
    form_for(record, options.merge(html: html, builder: Bootstrap3FormBuilder), &block)
  end

  BOOTSTRAP_FLASH_TYPES = {
    success: 'alert-success',
    error: 'alert-error',
    alert: 'alert-warning',
    notice: 'alert-info',
  }

  def navigation_for(visitor)
    if visitor
      visitor_type = visitor.class.name.demodulize.underscore.pluralize
      render "#{visitor_type}/nav"
    else
      render 'nav'
    end
  end

  def active?(path)
    path = path.split('?').first if path.is_a? String
    current_page?(path) ? 'active' : ''
  end

  def active_class(controller_names)
    Array(controller_names).include?(controller_name.sub("_controller", "")) ? "active" : ""
  end

  def bootstrap_class_for(flash_type)
    BOOTSTRAP_FLASH_TYPES[flash_type.to_sym]
  end

  def flash_messages
    flash.each do |flash_type, message|
      concat(content_tag(:div, class: "alert #{bootstrap_class_for(flash_type)} fade in") do
        concat content_tag(:button, 'x', class: "close", data: { dismiss: 'alert' })
        concat message
      end)
    end
    nil
  end

  def landing_page?
    controller.is_a?(PagesController) && params[:action] == "home"
  end

  def environment_disclaimer
    content_tag(:div, class: "alert #{bootstrap_class_for(:alert)} fade in") do
      content_tag(:p, t("application.environment_disclaimer"))
    end
  end

  def render_markdown(raw_markdown)
    Kramdown::Document.new(raw_markdown).to_html.html_safe
  end

  # Link used inside the terms and conditions text, which lives in the locale
  # files and therefore cannot call route helpers itself.
  def privacy_link(html_options = {})
    link_to t('application.privacy'), privacy_path, html_options
  end
end
