class Registration < ApplicationRecord
  belongs_to :event
  
  # --- FIX: Add this line to link the registration to a User account ---
  belongs_to :user, optional: true
  # ---------------------------------------------------------------------

  validates :first_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :last_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :age, presence: true, numericality: { greater_than: 0, less_than: 150 }
  validates :phone_number, presence: true, format: { with: /\A\d{10,15}\z/, message: "must be 10-15 digits" }

  validates :email, uniqueness: { scope: :event_id, message: "has already registered for this event" }

  validate :event_not_full

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def event_not_full
    if event && event.full? && !persisted?
      errors.add(:base, "This event is already full")
    end
  end
end