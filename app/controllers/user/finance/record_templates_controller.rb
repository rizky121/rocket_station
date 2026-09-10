# frozen_string_literal: true

class User::Finance::RecordTemplatesController < User::Finance::BaseController
  before_action :set_template, only: %i[show edit update destroy generate_now]
  before_action :set_accounts, only: %i[new edit create update]

  def index
    @q = current_user.finance_record_templates.ransack(params[:q])
    @templates = @q.result.order(created_at: :desc).page(params[:page]).per(15)
    templates_scope = current_user.finance_record_templates
    @recurring_count = templates_scope.where(recurring: true).count
    @total_count = templates_scope.count
  end

  def show
    redirect_to edit_user_finance_record_template_path(@template)
  end

  def new
    @template = current_user.finance_record_templates.build(record_type: :expense, recurring: false)
  end

  def edit; end

  def create
    @template = current_user.finance_record_templates.build(template_params)

    if @template.save
      redirect_to user_finance_record_templates_path, notice: 'Record template was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @template.update(template_params)
      redirect_to user_finance_record_templates_path, notice: 'Record template was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @template.destroy
    redirect_to user_finance_record_templates_path, notice: 'Record template was successfully removed.'
  end

  def starter_kit
    Finance::StarterKitService.generate_for(current_user)
    redirect_to user_finance_record_templates_path,
                notice: '✨ Starter recurring templates generated (Internet bill, Spotify, Salary).'
  end

  def generate_now
    record = build_record_from_template

    if record.save
      @template.update(last_generated_at: Time.current)
      redirect_to user_finance_records_path,
                  notice: "Transaction record generated successfully from template '#{@template.name}'."
    else
      redirect_to user_finance_record_templates_path,
                  alert: "Could not generate transaction: #{record.errors.full_messages.join(', ')}"
    end
  end

  private

  def set_template
    @template = current_user.finance_record_templates.find(params[:id])
  end

  def set_accounts
    @accounts = current_user.finance_accounts.order(name: :asc)
  end

  def build_record_from_template
    current_user.finance_records.build(
      record_template: @template,
      account: @template.account,
      record_type: @template.record_type,
      amount: @template.amount,
      income_category: @template.income_category,
      expense_category: @template.expense_category,
      description: "Generated from template: #{@template.name}",
      recorded_at: Time.current
    )
  end

  def template_params
    params.require(:finance_record_template).permit(
      :name, :account_id, :record_type, :income_category, :expense_category,
      :amount, :description, :recurring, :recurrence_type, :recurrence_day,
      :recurrence_month, :recurrence_starts_at, :recurrence_ends_at
    )
  end
end
