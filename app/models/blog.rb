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
                { label: "✓達成（自分）：#{title}", css_class: "task-bar badge-personal-done" }
            elsif actual_deadline_achieved?
                { label: "達成（本来）：#{title}", css_class: "task-bar badge-actual-done" }
            else
                { label: "完了：#{title}", css_class: "task-bar badge-late-done" }
            end
        elsif !completed?
            if personal_date == date && (personal_date >= today || actual_date.nil? || today > actual_date)
                css = personal_date >= today ? "task-bar badge-personal-upcoming" : "task-bar badge-overdue"
                label_prefix = personal_date >= today ? "【自分】" : "期限超過（自分用）"
                { label: "#{label_prefix}：#{title}", css_class: css }
            elsif actual_date == date && personal_date.present? && today > personal_date
                css = actual_date >= today ? "task-bar badge-actual-upcoming" : "task-bar badge-overdue"
                label_prefix = actual_date >= today ? "【本来】" : "期限超過（本来）"
                { label: "#{label_prefix}：#{title}", css_class: css }
            end
        end
    end

    def status_info(today = Date.current)
        personal_date = personal_deadline&.to_date
        actual_date   = start_time&.to_date
        completed_date = completed_at&.to_date

        if completed?
            if personal_deadline_achieved?
                { key: "early-done", label: "早期達成", description: "自分用の期限内に達成" }
            elsif actual_deadline_achieved?
                { key: "on-time-done", label: "本来の期限内", description: "本来の期限内に達成" }
            else
                { key: "late-done", label: "期限超過後に完了", description: "期限超過後に達成" }
            end
        else
            if actual_date.present? && today > actual_date
                { key: "past-both", label: "両期限超過", description: "両方の期限を超過" }
            elsif personal_date.present? && today > personal_date
                actual_label = actual_date ? "本来の期限：#{actual_date.strftime('%m/%d')}" : "本来の期限前"
                { key: "past-personal", label: "自分用期限超過", description: "自分用期限超過・#{actual_label}" }
            else
                personal_label = personal_date ? "自分用の期限：#{personal_date.strftime('%m/%d')}" : "計画通り進行中"
                { key: "before-personal", label: "期限前", description: personal_label }
            end
        end
    end

    def days_earlier_than_actual
        return nil unless personal_deadline_achieved? && start_time.present?

        days = (start_time.to_date - completed_at.to_date).to_i
        days.positive? ? days : nil
    end

    def completed_feedback
        return nil unless completed?

        if personal_deadline_achieved?
            {
            type: "early",
            icon: "🏆",
            text: "余裕を持った行動！完璧だ"
            }
        elsif actual_deadline_achieved?
            {
            type: "on-time",
            icon: "✨",
            text: "本来の期限にしっかり間に合わせた！最高"
            }
        else
            {
            type: "late",
            icon: "🌱",
            text: "完了できたこと自体が素晴らしい。次は少し早めに動いてみよう"
            }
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
