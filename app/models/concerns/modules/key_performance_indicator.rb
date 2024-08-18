# frozen_string_literal: true

module Modules
  module KeyPerformanceIndicator
    extend ActiveSupport::Concern

    def task_completition_rate
      return 0 if number_of_tasks.zero?

      ((number_of_completed.to_f / number_of_tasks) * 100).round(2)
    end

    def cycle_time
      return 0 if number_of_completed.zero?

      first_task = completed_tasks.oldest.limit(1).take
      last_task  = completed_tasks.newest.limit(1).take

      c_time = if first_task.present? || last_task.present?
                 (last_task.updated_at.to_time - first_task.created_at.to_time) / 1.hours
               else
                 0
               end

      (c_time.to_f / number_of_completed).round(2)
    end

    def lead_time
      return 0 if number_of_completed.zero?

      first_task = oldest_task
      last_task  = latest_task

      l_time = if first_task.present? || last_task.present?
                 (last_task.updated_at.to_time - first_task.created_at.to_time) / 1.hours
               else
                 0
               end

      (l_time.to_f / number_of_completed).round(2)
    end

    def throughput
      first_task = oldest_task
      last_task  = latest_task

      t_time = if first_task.present? || last_task.present?
                 (last_task.updated_at.to_time - first_task.created_at.to_time) / 1.hours
               else
                 0
               end

      time_period = (created_at.to_time - Time.current) / 1.hours

      (t_time.to_f / time_period).round(2)
    end

    def engagement_rate
      100
    end

    def defect_rate
      return 0 if number_of_completed.zero?

      defect_tasks = tasks.where.not(status: 'complete')
                          .where('tasks.created_at < ? ', 30.days.ago).count
      ((defect_tasks.to_f / number_of_completed) * 100).round(2)
    end

    def productivity(working_hours = 0)
      return 0 if working_hours.to_f.zero?

      ((number_of_completed.to_f / working_hours) * 188).round(2)
    end

    private

    def oldest_task
      tasks.oldest.limit(1).take
    end

    def latest_task
      completed_tasks.order(updated_at: :desc).limit(1).take || tasks.order(updated_at: :desc).limit(1).take
    end

    def completed_tasks
      tasks.complete
    end

    def number_of_completed
      completed_tasks.count
    end

    def number_of_tasks
      tasks.count
    end
  end
end
