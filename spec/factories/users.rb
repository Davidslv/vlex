FactoryBot.define do
  factory :user do
    name { 'David Silva' }
    email { 'david.silva@example.com' }
    account { nil }
  end
end
