# frozen_string_literal: true

class User::Finance::RecordsController < User::Finance::BaseController
  before_action :set_record, only: %i[show edit update destroy]
  before_action :set_accounts, only: %i[new edit create update quick_new]

  def index
    base_query = current_user.finance_records.includes(:account, :transfer_to_account)

    @start_date, @end_date, @date_range_str = Finance::DateRangeParserService.call(params[:date_range], params[:preset])
    base_query = base_query.where(recorded_at: @start_date..@end_date)

    if params[:category].present?
      cat = params[:category]
      if (inc_val = Finance::Record.income_categories[cat])
        base_query = base_query.where(income_category: inc_val)
      elsif (exp_val = Finance::Record.expense_categories[cat])
        base_query = base_query.where(expense_category: exp_val)
      end
    end

    base_query = base_query.where(account_id: params[:account_id]) if params[:account_id].present?
    base_query = base_query.where(record_type: params[:record_type]) if params[:record_type].present?

    total_inc_cents = base_query.income.sum(:amount_cents)
    total_exp_cents = base_query.expense.sum(:amount_cents)
    @total_income = Money.new(total_inc_cents)
    @total_expense = Money.new(total_exp_cents)
    @net_balance = @total_income - @total_expense
    @period_income = @total_income
    @period_expense = @total_expense
    @period_net = @net_balance

    @q = base_query.order(recorded_at: :desc, created_at: :desc).ransack(params[:q])
    @records = @q.result.page(params[:page]).per(params[:per_page] || 15)
    @total_count = @records.total_count

    @current_type = params[:record_type]
    start_str = Date.current.beginning_of_month.strftime('%Y-%m-01')
    end_str = Date.current.end_of_month.strftime('%Y-%m-%d')
    default_month_range = "#{start_str} to #{end_str}"
    @has_active_filters = params[:category].present? ||
                          params[:account_id].present? ||
                          params.dig(:q, :description_or_reference_no_cont).present? ||
                          (params[:date_range].present? && params[:date_range] != default_month_range)
    @active_accounts_for_select = current_user.finance_accounts.active.order(:name).map { |a| [a.name, a.id] }

    respond_to do |format|
      format.html
      format.csv do
        send_data Finance::CsvExportService.records_csv(@q.result),
                  filename: "Transactions_#{@date_range_str.gsub(/\s+/, '_')}.csv"
      end
    end
  end

  def show; end

  def new
    default_acc = current_user.finance_accounts.find_by(is_default: true) || current_user.finance_accounts.first
    @record = current_user.finance_records.new(
      recorded_at: Time.current,
      account_id: params[:account_id] || default_acc&.id
    )
  end

  def quick_new
    default_acc = current_user.finance_accounts.find_by(is_default: true) || current_user.finance_accounts.first
    @record = current_user.finance_records.new(
      recorded_at: Time.current,
      account_id: params[:account_id] || default_acc&.id,
      record_type: params[:type] || :expense
    )
    render layout: false
  end

  def edit; end

  def create
    recorded_at_param = params.dig(:finance_record, :recorded_at).to_s
    date_strings = recorded_at_param.split(',').map(&:strip).reject(&:blank?)
    record_type_param = params.dig(:finance_record, :record_type)
    return_url = resolve_return_url

    if date_strings.size > 1 && %w[income expense].include?(record_type_param)
      result = Finance::RecordBatchService.create_batch(
        user: current_user,
        record_params: record_params,
        date_strings: date_strings
      )
      if result[:success]
        redirect_to return_url,
                    notice: "Successfully created #{result[:count]} transactions across the selected dates."
      else
        @record = current_user.finance_records.new(record_params)
        @record.errors.add(:base, result[:error])
        render :new, status: :unprocessable_entity
      end
    else
      create_single_record(date_strings, return_url)
    end
  end

  def update
    if @record.update(record_params)
      redirect_to user_finance_records_path(filter_redirect_params), notice: 'Record was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @record.destroy
    redirect_to user_finance_records_path(filter_redirect_params), notice: 'Record was successfully deleted.'
  end

  def bulk_destroy
    ids = params[:ids] || []
    if ids.present?
      records = current_user.finance_records.where(id: ids)
      count = records.count
      records.destroy_all
      redirect_to user_finance_records_path(filter_redirect_params),
                  notice: "Successfully deleted #{count} transaction records."
    else
      redirect_to user_finance_records_path(filter_redirect_params), alert: 'No records were selected.'
    end
  end

  def bulk_export
    ids = params[:ids] || []
    records = if ids.present?
                current_user.finance_records.where(id: ids).order(recorded_at: :desc)
              else
                current_user.finance_records.order(recorded_at: :desc).limit(500)
              end

    csv_data = Finance::CsvExportService.records_csv(records)
    filename = "Transactions_Export_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv"

    respond_to do |format|
      format.csv { send_data csv_data, filename: filename, type: 'text/csv; charset=utf-8' }
      format.html { send_data csv_data, filename: filename, type: 'text/csv; charset=utf-8' }
      format.all { send_data csv_data, filename: filename, type: 'text/csv; charset=utf-8' }
    end
  end

  private

  def create_single_record(date_strings, return_url)
    if date_strings.present?
      single_date = begin
        DateTime.parse(date_strings.first)
      rescue StandardError
        Time.current
      end
    end
    final_params = single_date ? record_params.merge(recorded_at: single_date) : record_params
    @record = current_user.finance_records.new(final_params)

    if @record.save
      redirect_to return_url, notice: 'Record was successfully created.'
    elsif params[:from_modal] == 'true'
      flash[:alert] = @record.errors.full_messages.join(', ')
      redirect_to(request.referer.presence || user_finance_records_path)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def set_record
    @record = current_user.finance_records.find(params[:id])
  end

  def set_accounts
    @accounts = current_user.finance_accounts.order(name: :asc)
  end

  def filter_redirect_params
    params.permit(:date_range, :category, :account_id, :record_type, :page, q: {}).to_h
  end

  def resolve_return_url
    if params[:return_to].present?
      params[:return_to]
    elsif params[:from_modal] == 'true'
      request.referer.presence || user_finance_records_path
    else
      user_finance_records_path(filter_redirect_params)
    end
  end

  def record_params
    params.require(:finance_record).permit(
      :record_type, :account_id, :amount, :recorded_at,
      :description, :income_category, :expense_category,
      :transfer_to_account_id, :reference_no, :attachments, :attachments_data, :documents,
      :record_template_id
    )
  end
end
