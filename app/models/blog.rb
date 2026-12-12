class Blog < ApplicationRecord
    belongs_to :user

    validates :title, presence: true
    validates :start_time, presence: true
    validates :personal_deadline, presence: true

    validate :check_deadline

    def completed?
        completed_at.present?
    end

    def personal_deadline_achieved?
        return false unless completed? && personal_deadline.present?

        completed_at <= personal_deadline
    end

    def actual_deadline_achieved?
        return false unless completed? && start_time.present?

        completed_at <= start_time
    end

    private

    def check_deadline
        return if personal_deadline.blank? || start_time.blank?

        if personal_deadline > start_time
            errors.add(:personal_deadline, "は本来の期限以前に設定してください")
        end
  end
end
