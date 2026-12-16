class Blog < ApplicationRecord
    belongs_to :user

    validates :title, presence: true
    validates :start_time, presence: true
    validates :personal_deadline, presence: true

    validate :check_deadline

    validates :priority, inclusion: { in: [1, 2, 3] }

    def priority_label
        case priority
        when 1 then "高"
        when 2 then "中"
        when 3 then "低"
        else "中"
        end
    end

    def completed?
        completed_at.present?
    end

    def personal_deadline_achieved?
      return false unless completed? && personal_deadline.present?

      completed_at.to_date <= personal_deadline.to_date
    end

    def actual_deadline_achieved?
      return false unless completed? && start_time.present?

      completed_at.to_date <= start_time.to_date
    end

    def calendar_entry_for(date)
        today = Date.current
        personal_date = personal_deadline&.to_date
        actual_date   = start_time&.to_date
        completed_date = completed_at&.to_date

        if completed? && completed_date == date
            if personal_deadline_achieved?
            { label: "達成（自分用）：#{title}", css_class: "task-bar badge-personal-done" }
            elsif actual_deadline_achieved?
            { label: "達成（本来）：#{title}", css_class: "task-bar badge-actual-done" }
            else
            { label: "完了：#{title}", css_class: "task-bar badge-late-done" }
            end
        elsif !completed?
            if personal_date == date && (personal_date >= today || actual_date.nil? || today > actual_date)
            css = personal_date >= today ? "task-bar badge-personal-upcoming" : "task-bar badge-overdue"
            label_prefix = personal_date >= today ? "自分用" : "期限超過（自分用）"
            { label: "#{label_prefix}：#{title}", css_class: css }
            elsif actual_date == date && personal_date.present? && today > personal_date
            css = actual_date >= today ? "task-bar badge-actual-upcoming" : "task-bar badge-overdue"
            label_prefix = actual_date >= today ? "本来" : "期限超過（本来）"
            { label: "#{label_prefix}：#{title}", css_class: css }
            end
        end
    end

    private

    def check_deadline
        return if personal_deadline.blank? || start_time.blank?

        if personal_deadline > start_time
            errors.add(:personal_deadline, "は本来の期限以前に設定してください")
        end
  end
end
