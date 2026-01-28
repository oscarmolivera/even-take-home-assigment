FactoryBot.define do
  factory :album do
    name { "Abbey Road - Vinyl" }
    duration_in_minutes { 47 }

    association :artist
  end
end