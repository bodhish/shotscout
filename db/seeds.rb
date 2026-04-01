# System user for seeded plans
system_user = User.find_or_create_by!(email: "system@shotscout.app") do |u|
  u.username = "shotscout"
  u.password = SecureRandom.hex(20)
  u.skill_level = "experienced"
end

# Seed locations
locations_data = [
  { name: "Fort Kochi Beach Road", city: "Kochi", state: "Kerala", country: "India",
    latitude: 9.9658, longitude: 76.2426, place_types: ["beach", "waterfront", "heritage"] },
  { name: "Mattancherry / Jew Town", city: "Kochi", state: "Kerala", country: "India",
    latitude: 9.9577, longitude: 76.2597, place_types: ["market", "heritage", "street"] },
  { name: "Marine Drive Kochi", city: "Kochi", state: "Kerala", country: "India",
    latitude: 9.9816, longitude: 76.2757, place_types: ["waterfront", "promenade", "urban"] },
  { name: "Kumarakom Backwaters", city: "Kottayam", state: "Kerala", country: "India",
    latitude: 9.6175, longitude: 76.4301, place_types: ["waterfront", "nature", "boat"] },
  { name: "Thirunakkara Mahadeva Temple", city: "Kottayam", state: "Kerala", country: "India",
    latitude: 9.5916, longitude: 76.5222, place_types: ["temple", "heritage", "ceremony"] },
  { name: "Illikkal Kallu", city: "Kottayam", state: "Kerala", country: "India",
    latitude: 9.7833, longitude: 76.8333, place_types: ["hill", "nature", "trekking"] }
]

locations_data.each do |data|
  Location.find_or_create_by!(name: data[:name]) do |loc|
    loc.assign_attributes(data)
  end
end

# Seed sample plans for Fort Kochi
fort_kochi = Location.find_by!(name: "Fort Kochi Beach Road")

cinematic_tags = %w[cinematic moody sunset heritage].map { |t| Tag.find_or_create_with_category(t) }
food_tags = %w[food vlog street].map { |t| Tag.find_or_create_with_category(t) }
beginner_tags = %w[beginner-friendly quick].map { |t| Tag.find_or_create_with_category(t) }

plan1 = Plan.find_or_create_by!(title: "Sunset Cinematic Walk", location: fort_kochi) do |p|
  p.user = system_user
  p.story_theme = "Quiet evening at Fort Kochi"
  p.hook = "Fort Kochi feels different when the light starts falling."
  p.skill_level = "experienced"
  p.camera_types = ["phone", "mirrorless"]
  p.video_intent = "cinematic_reel"
  p.vibe = "moody"
  p.solo_or_group = "solo"
  p.time_of_day = "golden_hour"
  p.total_duration_seconds = 60
  p.caption = "Some places do half the storytelling for you."
  p.voiceover_script = "Fort Kochi feels different when the light starts falling."
  p.edit_notes = { sequence_strategy: "Start wide, alternate wide and detail", pacing: "Slow shots 2 and 6 to 70% speed", sound_design: "Ambient sound first 2 seconds, music bed from shot 3", music_mood: "Lo-fi acoustic, warm, 85-90 BPM" }
  p.alternate_conditions = { crowded: "Replace walking shots with static frames.", dark: "Lean into silhouettes.", rainy: "Shoot reflections and wet surfaces." }
  p.generation_status = "completed"
  p.average_rating = 4.5
  p.ratings_count = 3
end

[
  { position: 1, shot_name: "Wide establishing", framing: "Wide shot, landscape, sky in top half", camera_movement: "Static, hold steady", duration_seconds: 4, purpose: "Sets the scene.", pro_tip: "Include sky in top half for depth.", beginner_note: "This is an establishing shot. Every video needs one." },
  { position: 2, shot_name: "Slow pan, fishing nets", framing: "Wide, fishing nets fill frame", camera_movement: "Slow pan left to right", duration_seconds: 5, purpose: "Signature Fort Kochi visual.", pro_tip: "Keep horizon level.", beginner_note: "Pan means moving the camera sideways slowly." },
  { position: 3, shot_name: "Detail texture", framing: "Close-up, fill frame with texture", camera_movement: "Static macro", duration_seconds: 3, purpose: "Adds richness.", pro_tip: "Lock focus before recording.", beginner_note: "Get very close to a surface." },
  { position: 4, shot_name: "Walking silhouette", framing: "Medium-wide, subject small in frame", camera_movement: "Follow from behind", duration_seconds: 5, purpose: "Creates cinematic depth.", pro_tip: "Keep subject in lower third.", beginner_note: "Walk behind someone toward the light." },
  { position: 5, shot_name: "Hands close-up", framing: "Close-up, hands on railing", camera_movement: "Static, shallow focus", duration_seconds: 3, purpose: "Intimate moment.", pro_tip: "50mm f/2.8 on mirrorless.", beginner_note: "Tap to focus on the hands." },
  { position: 6, shot_name: "Low angle architecture", framing: "Low angle, building against sky", camera_movement: "Static, hold 4 seconds", duration_seconds: 4, purpose: "Monumental feeling.", pro_tip: "Point up at 45 degrees.", beginner_note: "Hold your phone low and point up at a building." },
  { position: 7, shot_name: "Street vendor", framing: "Medium shot, waist up", camera_movement: "Static, capture movement", duration_seconds: 5, purpose: "People are the soul of a place.", pro_tip: "Frame waist up for intimacy.", beginner_note: "Hold steady, let them move." },
  { position: 8, shot_name: "Closing wide", framing: "Wide, sunset reflections", camera_movement: "Static, hold 6 seconds", duration_seconds: 6, purpose: "The final breath.", pro_tip: "Find reflections on water.", beginner_note: "Just hold still and let the moment happen." }
].each do |shot_data|
  plan1.shots.find_or_create_by!(position: shot_data[:position]) do |s|
    s.assign_attributes(shot_data)
  end
end
plan1.tags = cinematic_tags

plan2 = Plan.find_or_create_by!(title: "Heritage Food Trail", location: fort_kochi) do |p|
  p.user = system_user
  p.story_theme = "Street food and spice markets"
  p.hook = "The best meals in Kochi are the ones you find on foot."
  p.skill_level = "intermediate"
  p.camera_types = ["phone"]
  p.video_intent = "food_vlog"
  p.vibe = "warm"
  p.solo_or_group = "solo"
  p.time_of_day = "morning"
  p.total_duration_seconds = 75
  p.generation_status = "completed"
  p.average_rating = 4.2
  p.ratings_count = 2
end
plan2.tags = food_tags

plan3 = Plan.find_or_create_by!(title: "Quick Phone Reel", location: fort_kochi) do |p|
  p.user = system_user
  p.story_theme = "Fort Kochi in 45 seconds"
  p.hook = "You don't need a plan to start. But it helps."
  p.skill_level = "beginner"
  p.camera_types = ["phone"]
  p.video_intent = "practice"
  p.vibe = "warm"
  p.solo_or_group = "solo"
  p.time_of_day = "afternoon"
  p.total_duration_seconds = 45
  p.generation_status = "completed"
  p.average_rating = 3.8
  p.ratings_count = 1
end
plan3.tags = beginner_tags

puts "Seeded #{Location.count} locations, #{Plan.count} plans, #{Shot.count} shots, #{Tag.count} tags"
