FactoryBot.define do
  factory :eval_suite do
    name          { Faker::Lorem.unique.words(number: 2).join(' ') + ' Suite' }
    description   { Faker::Lorem.sentence }
    system_prompt { 'You are a helpful AI assistant.' }
    status        { 'idle' }

    trait :with_cases do
      after(:create) do |suite|
        create_list(:eval_case, 3, eval_suite: suite)
      end
    end
  end
end
