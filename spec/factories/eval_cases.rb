FactoryBot.define do
  factory :eval_case do
    association :eval_suite
    input_text { Faker::Lorem.question }
    position   { 0 }
  end
end
