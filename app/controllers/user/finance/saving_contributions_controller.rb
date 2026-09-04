# frozen_string_literal: true

class User::Finance::SavingContributionsController < User::Finance::BaseController
  before_action :set_saving

  def new
    @contribution = @saving.saving_contributions.build(contributed_at: Date.current)
  end

  def create
    @contribution = @saving.saving_contributions.build(contribution_params)

    if @contribution.save
      redirect_to user_finance_saving_path(@saving), notice: 'Contribution was successfully added.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @contribution = @saving.saving_contributions.find(params[:id])
    @contribution.destroy
    redirect_to user_finance_saving_path(@saving), notice: 'Contribution was successfully removed.'
  end

  private

  def set_saving
    @saving = current_user.finance_savings.find(params[:saving_id])
  end

  def contribution_params
    params.require(:finance_saving_contribution).permit(:amount, :contributed_at, :notes)
  end
end
