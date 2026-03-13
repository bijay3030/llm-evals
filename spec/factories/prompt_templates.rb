FactoryBot.define do
  factory :prompt_template do
    name          { Faker::Lorem.unique.words(number: 3).join(' ') }
    system_prompt { 'You are a helpful AI assistant.' }
    user_prompt   { 'Tell me about {{topic}}' }
    tags          { ['test', 'dev'] }
    description   { Faker::Lorem.sentence }
  end
end
