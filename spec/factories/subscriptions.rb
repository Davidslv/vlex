FactoryBot.define do
  factory :subscription do
    account { nil }
    product { nil }
    number_of_licenses { 1 }
    issued_at { 1.day.ago }
    expires_at { 1.year.from_now }
  end
end
