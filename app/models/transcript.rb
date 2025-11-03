class Transcript < ApplicationRecord

  enum :status, { pending: "pending", completed: "completed" }

  validates :content, presence: true
  validates :language, presence: true

  before_create { self.status ||= :pending }

end
