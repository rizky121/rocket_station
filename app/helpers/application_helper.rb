# frozen_string_literal: true

module ApplicationHelper
  def strip_quill_html(text)
    return '' if text.blank?

    ActionController::Base.helpers.strip_tags(text.to_s).gsub(/&nbsp;/, ' ').strip
  end

  def load_flash_alert
    return '' if flash[:alert].blank?

    render partial: 'shared/global/components/alert', locals: { alert: flash[:alert] }
  end

  def load_flash_notice
    return '' if flash[:notice].blank?

    render partial: 'shared/global/components/notice', locals: { notice: flash[:notice] }
  end

  def load_rsvps_toasts
    return if @rsvps_reminders.blank?

    render partial: 'shared/global/components/toast', locals: { toasts_data: @rsvps_reminders }
  end

  def date_formater(date_data = nil, date_format = '%d/%m/%Y')
    return '' if !date_data.respond_to?(:to_date) || date_data.blank?

    if date_format.include?('%A') || date_format.include?('%a')
      day         = I18n.l(date_data, format: '%A')
      date_format = date_format.gsub('%A', day).gsub('%a', day)
    end

    begin
      date_data.strftime(date_format)
    rescue StandardError
      ''
    end
  end

  def time_formater(date_data = nil, date_format = '%I:%M %p')
    return '' if !date_data.respond_to?(:to_date) || date_data.blank?

    begin
      date_data.strftime(date_format)
    rescue StandardError
      ''
    end
  end

  def datetime_formater(date_data = nil, date_format = nil)
    return '' if !date_data.respond_to?(:to_date) || date_data.blank?

    if date_format.present?
      begin
        date_data.strftime(date_format)
      rescue StandardError
        nil
      end
    else
      "#{date_formater(date_data)} #{time_formater(date_data)}"
    end
  end

  def display_time_periods(start_period, end_period)
    start_time = date_formater(start_period)
    end_time   = date_formater(end_period)

    if start_time.eql?(end_time)
      "#{datetime_formater(start_period)} - #{time_formater(end_period)}"
    else
      "#{datetime_formater(start_period)} - #{datetime_formater(end_period)}"
    end
  end

  def times_ago(datetime)
    if time_ago_in_words(datetime).include?('translation missing')
      "#{time_ago_in_words(datetime, locale: :en)} ago"
    else
      "#{time_ago_in_words(datetime)} ago"
    end
  end

  def show_svg(path)
    return if path.blank?

    File.open("app/assets/images/#{path}", 'rb') do |file|
      raw file.read
    end
  end

  def asset_image(file)
    return 'no-image.png' if file.blank? || !file.respond_to?(:url)

    file.url
  end

  def selected_locale
    system_setting.languages_with_code.key(I18n.locale).to_s
  end

  def default_file_icon(file)
    return nil if file.blank?

    file_type = file.mime_type
    if file_type.include?('image')
      asset_image(file)
    elsif file_type.include?('pdf')
      'pdf.svg'
    elsif file_type.include?('msword') || file_type.include?('wordprocessingml.document')
      'doc.svg'
    else
      'upload.svg'
    end
  end

  def image?(mime_type)
    mime_type.to_s.include?('image')
  end

  def attachment_link(attachment)
    return attachment.url if image?(attachment.mime_type)

    preview_pdf_path(
      title: attachment.metadata['filename'],
      file_path: attachment.url,
      file_type: attachment.metadata['mime_type']
    )
  end

  def no_table_record(objects = [], columns = 5, message = 'No record found')
    "<tr><td colspan='#{columns}' class='text-center'>#{message}</tr>".html_safe if objects.blank?
  end

  def table_row_index(objects, idx = 0)
    current_index = idx.to_i + 1
    return current_index unless objects.respond_to?(:current_page)

    page_index = objects.current_page - 1
    start_index = (page_index * objects.current_per_page)

    start_index + current_index
  end

  def page_info(objects)
    return if objects.blank?

    total_count  = objects.total_count
    index_count1 = table_row_index(objects, 0)
    index_count2 = if objects.last_page?
                     objects.total_count
                   else
                     table_row_index(objects, (objects.current_per_page - 1))
                   end

    "<div class='mb-sm-5 text-center'>Showing #{index_count1} - #{index_count2} of #{total_count} entries</div>"
  end

  def build_select_options(objects, columns = { label: ['name'], value: 'id' })
    return [] if objects.blank?

    data = []
    objects.each do |object|
      next if object.blank?

      # set select option label
      label = columns[:label].map { |column_label| object.send(column_label).to_s }
      label = label.reject(&:blank?).join(' - ')
      # set select option value
      value = object.send(columns[:value])

      data << [label, value]
    end

    data
  end

  def avatar_url(file)
    return asset_path 'default-avatar.png' unless file.respond_to?(:url)

    file.url
  end

  def avatar_user_indicator(user)
    vibility      = user.try(:visibility).to_s
    border_colors = { 'online' => 'success', 'idle' => 'warning', 'do_not_disturb' => 'danger' }

    {
      border_class: (border_colors.keys.include?(vibility) ? 'cursor-pointer rounded-circle' : nil),
      border_color: border_colors[vibility]
    }.compact
  end

  def cover_picture_url(file)
    return asset_path 'no-image.png' if file.blank?
    return file if file.instance_of?(String)

    file.url
  end

  def active_section?(section_name, current_section, is_default = false, section_class = 'active')
    section_class ||= 'active'
    return section_class if section_name.eql?(current_section) || is_default
  end

  def submit_label(obj = nil)
    return 'Save Changes' unless obj.try(:new_record?)
    return 'Submit' unless obj.blank?
  end

  def ticked_badge(is_ticked)
    if is_ticked
      show_svg('icons/duotone/arrows/arr085.svg')
    else
      show_svg('icons/duotone/arrows/arr088.svg')
    end
  end

  def submit_button(obj = nil, options = {})
    return nil if obj.blank?

    default_options = Rails.application.config.swal_config[:submit_button]
    options = {} if !options.respond_to?(:to_h) || options.blank?
    options = default_options.deep_merge(options)

    button_label = if show_svg(options[:icon_path]).present?
                     "<span class='svg-icon svg-icon-1 mx-2'>#{show_svg(options[:icon_path])}</span> #{options[:label]}"
                   else
                     options[:label]
                   end

    link_to button_label.html_safe,
            options[:path],
            id: options[:id],
            class: "#{options[:button_class]} #{options[:confirm_message_class]}",
            data: options[:data]
  end

  def delete_button(obj, options = {})
    return nil if obj.blank?

    default_options = Rails.application.config.swal_config[:delete_button]
    options = {} if !options.respond_to?(:to_h) || options.blank?
    options = default_options.deep_merge(options)

    button_label = if show_svg(options[:icon_path]).present?
                     "<span class='svg-icon svg-icon-1 mx-2'>#{show_svg(options[:icon_path])}</span> #{options[:label]}"
                   else
                     options[:label]
                   end

    link_to button_label.html_safe,
            options[:path],
            id: options[:id],
            class: "#{options[:button_class]} #{options[:confirm_message_class]}",
            data: options[:data]
  end

  def default_web_url
    ENV.fetch('DEFAULT_WEB_URL', 'http://localhost:3000')
  end

  def money_format(amount = 0, currency = 'MYR', currency_only = false)
    amount_format = Money.from_amount(amount, currency).format
    amount_format.gsub!('0.00', '') if currency_only

    amount_format
  rescue StandardError
    amount
  end

  def ransack_params
    param = (params[:q] || {})
    return {} if param.blank?

    param.delete_if { |_key, value| value.blank? }
  end

  def sanitize_text(text = '')
    html_text = ActionView::Base.full_sanitizer.sanitize(text).to_s
    CGI.unescapeHTML(html_text)
  end

  def boolean_option(key1 = 'Yes', key2 = 'No')
    [[key1, true], [key2, false]]
  end

  def label_yes_no(condition = nil)
    label_yes = 'Yes'
    label_no  = 'No'

    return label_yes if condition.eql?(true) || condition.try(:downcase).eql?('true')

    label_no
  end

  # def sidebar_active?
  #   return true if current_admin.preferences[:sidebar].nil?

  #   current_admin.preferences[:sidebar]
  # end

  def home_url
    return user_dashboard_path if user_signed_in?

    default_root_path
  end

  # def admin_profile_path(object)
  #   case object.class.name
  #   when 'Admin'
  #     admin_path(object)
  #   when 'Guest'
  #     admin_guest_path(object)
  #   when 'User'
  #     admin_user_path(object)
  #   else
  #     'javascript:void(0);'
  #   end
  # end

  def user_profile_tab_path(tab)
    return user_profiles_path(tab: tab) unless controller_name.eql?('profiles')

    "##{tab}"
  end

  def avatar_icon(object, show_style = :circle)
    case show_style.to_sym
    when :rectangle
      icon = if object.instance_of?(Guest)
               "<span class='symbol-label bg-warning text-inverse-warning fw-bolder'>#{object.name.first.upcase}</span>"
             else
               image_tag avatar_url(object.avatar), alt: 'Avatar', class: 'thumbnail-image-center'
             end

      html = "<div class='symbol symbol-50px me-5'>#{icon}</div>"
    else
      icon = if object.instance_of?(Guest) || object&.avatar_data.blank?
               "<span class='symbol-label bg-warning text-inverse-warning fw-bolder'>#{object.name.first.upcase}</span>"
             else
               image_tag object.avatar_url, alt: 'Pic'
             end

      html = "<div class='symbol symbol-35px symbol-circle' " \
             "data-bs-toggle='tooltip' title='#{object.name}'>#{icon}</div>"
    end

    html
  end

  def locale_field(prefix, language = system_setting.language[:name], output_type = :sym)
    lang_code = system_setting.languages_with_code[language]
    result    = if lang_code.present?
                  "#{prefix}_#{lang_code}"
                else
                  prefix.to_s
                end

    return result.to_sym if output_type.eql?(:sym)

    result
  end
end
