# Form builder for the public (non-admin) forms. It replaces the abandoned
# formtastic-bootstrap gem and renders the same Bootstrap 3 markup, so the
# public UI looks unchanged until the Tailwind redesign:
#
#   <div class="string input required stringish form-group [has-error]" id="user_email_input">
#     <span class="form-label"><label for="user_email" class=" control-label">E-Mail *</label></span>
#     <span class="form-wrapper"><input class="form-control" ...><span class="help-block">hint</span></span>
#   </div>
#
# Only the subset of the Formtastic API the views use is implemented:
# #input (string, email, phone, password, text, number, select, check_boxes,
# boolean, hidden, datetime_select), #inputs and #semantic_errors.
class Bootstrap3FormBuilder < ActionView::Helpers::FormBuilder
  REQUIRED_STRING = " *".freeze

  DATETIME_FRAGMENTS = {
    day: "col-sm-2",
    month: "col-sm-2",
    year: "col-sm-2",
    hour: "col-sm-offset-2 col-sm-2",
    minute: "col-sm-2",
  }.freeze

  STRINGISH = [:string, :email, :phone, :password, :number].freeze

  def input(method, options = {})
    options = options.dup
    type = (options.delete(:as) || default_input_type(method, options)).to_sym
    without_field_error_proc { send(:"#{type}_input", method, options) }
  end

  # <fieldset class="inputs">...</fieldset>
  def inputs(&block)
    @template.content_tag(:fieldset, @template.capture(&block), class: "inputs")
  end

  # Base errors (and errors on the given attributes) as a Bootstrap alert.
  def semantic_errors(*methods)
    messages = (methods.flat_map { |m| object.errors.full_messages_for(m) } + object.errors[:base]).compact
    return if messages.empty?

    @template.content_tag(:div, class: "alert alert-error error-list") do
      @template.content_tag(:ul, class: "error-list") do
        @template.safe_join(messages.map { |m| @template.content_tag(:li, m) })
      end
    end
  end

  private

  # -- input types ---------------------------------------------------------

  def string_input(method, options)
    stringish(:string, method, options) { |html| text_field(method, html) }
  end

  def email_input(method, options)
    stringish(:email, method, options) { |html| email_field(method, html) }
  end

  def phone_input(method, options)
    stringish(:phone, method, options) { |html| telephone_field(method, html) }
  end

  def password_input(method, options)
    stringish(:password, method, options) { |html| password_field(method, html) }
  end

  def number_input(method, options)
    stringish(:number, method, options) { |html| number_field(method, { step: "any" }.merge(html)) }
  end

  def text_input(method, options)
    wrapped(:text, method, options) { |html| text_area(method, html) }
  end

  def hidden_input(method, options)
    html = options.fetch(:input_html, {}).dup
    wrapped(:hidden, method, options, form_control: false) { hidden_field(method, html) }
  end

  def select_input(method, options)
    attribute = association_reflection(method) ? association_reflection(method).foreign_key.to_sym : method
    choices = options.delete(:collection) || association_collection(method)
    wrapped(:select, method, options, label_for: attribute) do |html|
      select(attribute, choices, { include_blank: options.fetch(:include_blank, true) }, html)
    end
  end

  def boolean_input(method, options)
    label_text = options.key?(:label) ? options[:label] : label_text_for(method)
    html = options.fetch(:input_html, {})
    hidden = hidden_field(method, value: "0", id: nil)
    field = check_box(method, html.merge(include_hidden: false))
    body = label(method, class: " control-label") { field + label_text }
    wrapper(:boolean, method, options, extra_class: "checkbox") do
      @template.content_tag(:span, hidden + body + inline_hints_and_errors(method, options), class: "form-wrapper")
    end
  end

  def check_boxes_input(method, options)
    ids_method = :"#{method.to_s.singularize}_ids"
    collection = options.delete(:collection) || association_collection(method)
    boxes = collection_check_boxes(ids_method, collection, :last, :first, include_hidden: false) do |b|
      @template.content_tag(:div, b.label(class: "choice") { b.check_box + b.text }, class: "checkbox")
    end
    hidden = @template.hidden_field_tag("#{object_name}[#{ids_method}][]", "", id: "#{dom_prefix}_#{method}_none")
    label_html = @template.content_tag(:span, @template.content_tag(:label, label_text_for(method), class: " control-label"), class: "form-label")
    wrapper(:check_boxes, method, options) do
      label_html + @template.content_tag(:span, hidden + boxes + inline_hints_and_errors(method, options), class: "form-wrapper")
    end
  end

  def datetime_select_input(method, options)
    value = object.public_send(method)
    html = input_html_options(method, options)
    row = @template.content_tag(:div, class: "row") do
      @template.safe_join(DATETIME_FRAGMENTS.map do |fragment, css|
        @template.content_tag(:div, class: css) do
          @template.public_send(
            :"select_#{fragment}", value,
            { prefix: object_name, field_name: "#{method}(#{fragment_position(fragment)}i)",
              include_blank: true, minute_step: options[:minute_step] }.compact,
            html.merge(id: "#{dom_prefix}_#{method}_#{fragment_position(fragment)}i"),
          )
        end
      end)
    end
    wrapped(:datetime_select, method, options) { row }
  end

  # -- markup helpers ------------------------------------------------------

  # Errors are rendered as has-error + help-block; Rails' default
  # <div class="field_with_errors"> wrapper is switched off like Formtastic did.
  def without_field_error_proc
    original = ActionView::Base.field_error_proc
    ActionView::Base.field_error_proc = proc { |html, _| html }
    yield
  ensure
    ActionView::Base.field_error_proc = original
  end

  def stringish(type, method, options, &block)
    wrapped(type, method, options) do |html|
      if maxlength_for(method) && type != :number
        html[:maxlength] ||= maxlength_for(method)
        html[:size] = nil unless html.key?(:size) # Rails copies maxlength into size otherwise
      end
      block.call(html)
    end
  end

  # wrapper div > optional label span + form-wrapper span(field, hints, errors)
  def wrapped(type, method, options, form_control: true, label_for: method)
    html = form_control ? input_html_options(method, options) : {}
    field = yield(html)
    label_html =
      if options[:label] == false
        "".html_safe
      else
        @template.content_tag(:span, label(label_for, label_text_for(method, options), class: " control-label"), class: "form-label")
      end
    wrapper(type, method, options) do
      label_html + @template.content_tag(:span, field + inline_hints_and_errors(method, options), class: "form-wrapper")
    end
  end

  def wrapper(type, method, options, extra_class: nil, &block)
    classes = [type, "input"]
    classes << "error" if errors_for(method).any?
    classes << (required?(method) ? "required" : "optional")
    classes << "numeric" if type == :number
    classes << "stringish" if STRINGISH.include?(type)
    classes << "form-group"
    classes << "has-error" if errors_for(method).any?
    classes << extra_class if extra_class
    @template.content_tag(:div, @template.capture(&block), class: classes.join(" "), id: "#{dom_prefix}_#{method}_input")
  end

  def input_html_options(method, options)
    html = options.fetch(:input_html, {}).dup
    html[:class] ||= "error" if errors_for(method).any?
    html[:class] = [html[:class], "form-control"].compact.join(" ")
    html[:placeholder] = placeholder_for(method, options[:placeholder]) if options[:placeholder]
    html[:required] = true if required?(method)
    # Top-level :autofocus / :autocomplete were ignored by formtastic-bootstrap;
    # only input_html reaches the field, which keeps the markup unchanged.
    html
  end

  def inline_hints_and_errors(method, options)
    parts = []
    parts << @template.content_tag(:span, options[:hint], class: "help-block") if options[:hint].present?
    errors = errors_for(method)
    parts << @template.content_tag(:span, errors.to_sentence, class: "help-block") if errors.any?
    @template.safe_join(parts)
  end

  def label_text_for(method, options = {})
    text = options[:label].presence || object.class.human_attribute_name(method)
    required?(method) ? "#{text}#{REQUIRED_STRING}" : text
  end

  def placeholder_for(method, placeholder)
    return placeholder unless placeholder == true

    I18n.t("formtastic.placeholders.#{object.model_name.i18n_key}.#{method}",
           default: [:"formtastic.placeholders.#{method}", ""])
  end

  def errors_for(method)
    return [] unless object.respond_to?(:errors)

    keys = [method]
    reflection = association_reflection(method)
    keys << reflection.foreign_key.to_sym if reflection
    keys.flat_map { |k| object.errors[k] }.uniq
  end

  # Mirrors Formtastic: required when an applicable presence, inclusion or
  # length (minimum > 0) validator is defined for the attribute.
  def required?(method)
    return false unless object.class.respond_to?(:validators_on)

    object.class.validators_on(method).any? do |validator|
      next false unless validator_applies?(validator)

      case validator.kind
      when :presence then true
      when :inclusion then !validator.options[:allow_blank]
      when :length
        !validator.options[:allow_blank] && minimum_length(validator).to_i.positive?
      else false
      end
    end
  end

  def validator_applies?(validator)
    on = Array(validator.options[:on])
    return false if on.any? && !on.include?(object.new_record? ? :create : :update)
    return false if validator.options[:if] && !evaluate_condition(validator.options[:if])
    return false if validator.options[:unless] && evaluate_condition(validator.options[:unless])

    true
  end

  def evaluate_condition(condition)
    case condition
    when Symbol, String then object.send(condition)
    when Proc then condition.arity.zero? ? object.instance_exec(&condition) : condition.call(object)
    else Array(condition).all? { |c| evaluate_condition(c) }
    end
  end

  def minimum_length(validator)
    validator.options[:minimum] || validator.options[:is] || (validator.options[:within] || validator.options[:in])&.min
  end

  def maxlength_for(method)
    return unless object.class.respond_to?(:validators_on)

    validator = object.class.validators_on(method).find { |v| v.kind == :length && validator_applies?(v) }
    return unless validator

    validator.options[:maximum] || validator.options[:is] || (validator.options[:within] || validator.options[:in])&.max
  end

  def default_input_type(method, options = {})
    return :select if options[:collection] || association_reflection(method)
    return :select if object.class.respond_to?(:defined_enums) && object.class.defined_enums.key?(method.to_s)

    column = object.class.respond_to?(:columns_hash) && object.class.columns_hash[method.to_s]
    case column&.type
    when :text then :text
    when :integer, :float, :decimal then :number
    when :boolean then :boolean
    when :datetime, :timestamp then :datetime_select
    else
      case method.to_s
      when /password/ then :password
      when /email/ then :email
      when /phone|fax/ then :phone
      else :string
      end
    end
  end

  def association_reflection(method)
    object.class.respond_to?(:reflect_on_association) && object.class.reflect_on_association(method)
  end

  def association_collection(method)
    reflection = association_reflection(method)
    reflection.klass.all.map { |record| [collection_label(record), record.id] }
  end

  def collection_label(record)
    [:to_label, :display_name, :full_name, :name, :title].each do |m|
      return record.public_send(m) if record.respond_to?(m)
    end
    record.to_s
  end

  def fragment_position(fragment)
    { year: 1, month: 2, day: 3, hour: 4, minute: 5 }.fetch(fragment)
  end

  # "event[shifts_attributes][0]" -> "event_shifts_attributes_0"
  def dom_prefix
    object_name.to_s.gsub(/\]\[|[^-a-zA-Z0-9:.]/, "_").sub(/_$/, "")
  end
end
