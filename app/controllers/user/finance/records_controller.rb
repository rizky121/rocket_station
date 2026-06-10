# frozen_string_literal: true

class User::Finance::RecordsController < User::Finance::BaseController
  before_action :set_record, only: %i[show edit update destroy]
  before_action :set_form_data, only: %i[new edit create update]

  def index
    @selected_month = parse_selected_month
    month_start = @selected_month.beginning_of_month
    month_end   = @selected_month.end_of_month

    base_query = current_user.finance_records
                             .includes(:account, :transfer_to_account)
                             .where(recorded_at: month_start..month_end)
                             .order(recorded_at: :desc, created_at: :desc)

    @q = base_query.ransack(params[:q])
    @records = @q.result.page(params[:page]).per(15)
  end

  def show; end

  def new
    @record = current_user.finance_records.new(recorded_at: Time.current)
  end

  def edit; end

  def create
    @record = current_user.finance_records.new(record_params)

    debugger
    if @record.save
      redirect_to user_finance_records_path, notice: 'Record was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @record.update(record_params)
      redirect_to user_finance_records_path, notice: 'Record was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @record.destroy
    redirect_to user_finance_records_path, notice: 'Record was successfully deleted.'
  end

  private

  def set_record
    @record = current_user.finance_records.find(params[:id])
  end

  def set_form_data
    @accounts = current_user.finance_accounts.active.order(:name)
    @templates = current_user.finance_record_templates.order(:name)
  end

  def parse_selected_month
    if params[:month].present?
      Date.strptime(params[:month], '%Y-%m').beginning_of_month
    else
      Date.current.beginning_of_month
    end
  rescue ArgumentError
    Date.current.beginning_of_month
  end

  def record_params
    params.require(:finance_record).permit(
      :record_type, :account_id, :amount, :recorded_at, 
      :description, :income_category, :expense_category, 
      :transfer_to_account_id, :reference_no, :documents,
      :record_template_id
    )
  end
end
