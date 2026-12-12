class Tweet < ApplicationRecord

    belongs_to :user
  
    before_validation :sync_body_and_reflection

    validates :reflection, presence: true
    validates :if_action, presence: true
    validates :then_action, presence: true
    validates :target_date, presence: true
    validates :status, inclusion: { in: [0, 1, 2] }

    private

    def sync_body_and_reflection
        self.reflection = body if reflection.blank? && body.present?
        self.body = reflection if body.blank? && reflection.present?
    end
end
