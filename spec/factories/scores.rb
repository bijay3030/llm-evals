FactoryBot.define do
  factory :score do
    association :run
    score      { rand(1..10) }
    reasoning  { Faker::Lorem.paragraph }
    strengths  { ['Clear', 'Accurate'] }
    weaknesses { ['Could be shorter'] }
    scored_by  { 'auto' }

    trait :human do
      scored_by { 'human' }
    end

    trait :high do
      score { rand(8..10) }
    end

    trait :low do
      score { rand(1..4) }
    end
  end
end
