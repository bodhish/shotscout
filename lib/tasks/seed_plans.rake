namespace :seed do
  desc "Generate AI plans for all locations without plans (requires OPENAI_API_KEY)"
  task plans: :environment do
    unless ENV["OPENAI_API_KEY"].present? || Rails.application.credentials.dig(:openai, :api_key).present?
      puts "ERROR: Set OPENAI_API_KEY to generate plans."
      exit 1
    end

    system_user = User.find_or_create_by!(email: "system@shotscout.app") do |u|
      u.username = "shotscout"
      u.password = SecureRandom.hex(20)
      u.skill_level = "experienced"
    end

    styles = [
      { video_intent: "cinematic_reel", vibe: "cinematic", skill_level: "experienced", camera_types: ["mirrorless", "phone"], time_of_day: "golden_hour", solo_or_group: "solo" },
      { video_intent: "food_vlog",      vibe: "warm",      skill_level: "intermediate", camera_types: ["phone"],               time_of_day: "morning",     solo_or_group: "solo" },
      { video_intent: "practice",       vibe: "warm",      skill_level: "beginner",     camera_types: ["phone"],               time_of_day: "afternoon",   solo_or_group: "solo" }
    ]

    Location.find_each do |location|
      existing = location.plans.completed.count
      needed = [3 - existing, 0].max

      if needed == 0
        puts "#{location.name}: already has #{existing} plans, skipping"
        next
      end

      styles.first(needed).each_with_index do |style, i|
        print "  Generating plan #{i + 1}/#{needed} for #{location.name}..."
        begin
          generator = PlanGenerator.new(
            location: location,
            params: style.merge(user: system_user)
          )
          plan = generator.generate!
          puts " OK (#{plan.title}, #{plan.shots.count} shots)"
        rescue => e
          puts " FAILED: #{e.message}"
        end
        sleep 1 # Rate limit courtesy
      end
    end

    puts "\nDone. #{Plan.completed.count} total plans across #{Location.count} locations."
  end

  desc "Seed 100+ Indian tourist locations (no API key needed)"
  task locations: :environment do
    locations = [
      # Kerala
      { name: "Fort Kochi Beach Road", city: "Kochi", state: "Kerala", country: "India", latitude: 9.9658, longitude: 76.2426, place_types: %w[beach waterfront heritage] },
      { name: "Mattancherry / Jew Town", city: "Kochi", state: "Kerala", country: "India", latitude: 9.9577, longitude: 76.2597, place_types: %w[market heritage street] },
      { name: "Marine Drive Kochi", city: "Kochi", state: "Kerala", country: "India", latitude: 9.9816, longitude: 76.2757, place_types: %w[waterfront promenade urban] },
      { name: "Kumarakom Backwaters", city: "Kottayam", state: "Kerala", country: "India", latitude: 9.6175, longitude: 76.4301, place_types: %w[waterfront nature boat] },
      { name: "Thirunakkara Mahadeva Temple", city: "Kottayam", state: "Kerala", country: "India", latitude: 9.5916, longitude: 76.5222, place_types: %w[temple heritage ceremony] },
      { name: "Illikkal Kallu", city: "Kottayam", state: "Kerala", country: "India", latitude: 9.7833, longitude: 76.8333, place_types: %w[hill nature trekking] },
      { name: "Alleppey Backwaters", city: "Alappuzha", state: "Kerala", country: "India", latitude: 9.4981, longitude: 76.3388, place_types: %w[waterfront boat nature] },
      { name: "Munnar Tea Gardens", city: "Munnar", state: "Kerala", country: "India", latitude: 10.0889, longitude: 77.0595, place_types: %w[hill nature plantation] },
      { name: "Athirappilly Falls", city: "Thrissur", state: "Kerala", country: "India", latitude: 10.2857, longitude: 76.5697, place_types: %w[waterfall nature forest] },
      { name: "Varkala Cliff Beach", city: "Varkala", state: "Kerala", country: "India", latitude: 8.7337, longitude: 76.7156, place_types: %w[beach cliff nature] },
      { name: "Kovalam Lighthouse Beach", city: "Thiruvananthapuram", state: "Kerala", country: "India", latitude: 8.3997, longitude: 76.9789, place_types: %w[beach lighthouse waterfront] },
      { name: "Wayanad Edakkal Caves", city: "Wayanad", state: "Kerala", country: "India", latitude: 11.6300, longitude: 76.2200, place_types: %w[cave heritage trekking] },

      # Tamil Nadu
      { name: "Marina Beach", city: "Chennai", state: "Tamil Nadu", country: "India", latitude: 13.0500, longitude: 80.2824, place_types: %w[beach waterfront urban] },
      { name: "Meenakshi Amman Temple", city: "Madurai", state: "Tamil Nadu", country: "India", latitude: 9.9195, longitude: 78.1193, place_types: %w[temple heritage ceremony] },
      { name: "Ooty Botanical Gardens", city: "Ooty", state: "Tamil Nadu", country: "India", latitude: 11.4143, longitude: 76.6950, place_types: %w[garden nature hill] },
      { name: "Mahabalipuram Shore Temple", city: "Mahabalipuram", state: "Tamil Nadu", country: "India", latitude: 12.6168, longitude: 80.1996, place_types: %w[temple heritage beach] },

      # Karnataka
      { name: "Hampi Ruins", city: "Hampi", state: "Karnataka", country: "India", latitude: 15.3350, longitude: 76.4600, place_types: %w[heritage ruins monument] },
      { name: "Coorg Coffee Estates", city: "Coorg", state: "Karnataka", country: "India", latitude: 12.3375, longitude: 75.8069, place_types: %w[plantation nature hill] },
      { name: "Mysore Palace", city: "Mysuru", state: "Karnataka", country: "India", latitude: 12.3051, longitude: 76.6551, place_types: %w[palace heritage monument] },
      { name: "Gokarna Beach", city: "Gokarna", state: "Karnataka", country: "India", latitude: 14.5479, longitude: 74.3188, place_types: %w[beach nature trekking] },

      # Goa
      { name: "Anjuna Beach", city: "Anjuna", state: "Goa", country: "India", latitude: 15.5740, longitude: 73.7413, place_types: %w[beach market nightlife] },
      { name: "Old Goa Churches", city: "Old Goa", state: "Goa", country: "India", latitude: 15.5009, longitude: 73.9116, place_types: %w[church heritage monument] },
      { name: "Palolem Beach", city: "Canacona", state: "Goa", country: "India", latitude: 15.0100, longitude: 74.0230, place_types: %w[beach nature waterfront] },

      # Rajasthan
      { name: "Hawa Mahal", city: "Jaipur", state: "Rajasthan", country: "India", latitude: 26.9239, longitude: 75.8267, place_types: %w[palace heritage monument] },
      { name: "Mehrangarh Fort", city: "Jodhpur", state: "Rajasthan", country: "India", latitude: 26.2984, longitude: 73.0183, place_types: %w[fort heritage monument] },
      { name: "Jaisalmer Fort", city: "Jaisalmer", state: "Rajasthan", country: "India", latitude: 26.9124, longitude: 70.9133, place_types: %w[fort heritage desert] },
      { name: "Lake Pichola", city: "Udaipur", state: "Rajasthan", country: "India", latitude: 24.5764, longitude: 73.6808, place_types: %w[lake waterfront palace] },
      { name: "Pushkar Lake", city: "Pushkar", state: "Rajasthan", country: "India", latitude: 26.4899, longitude: 74.5542, place_types: %w[lake temple heritage] },
      { name: "Sam Sand Dunes", city: "Jaisalmer", state: "Rajasthan", country: "India", latitude: 26.8700, longitude: 70.5400, place_types: %w[desert nature landscape] },

      # North India
      { name: "Taj Mahal", city: "Agra", state: "Uttar Pradesh", country: "India", latitude: 27.1751, longitude: 78.0421, place_types: %w[monument heritage landmark] },
      { name: "Varanasi Ghats", city: "Varanasi", state: "Uttar Pradesh", country: "India", latitude: 25.3176, longitude: 83.0067, place_types: %w[waterfront heritage ceremony] },
      { name: "India Gate", city: "New Delhi", state: "Delhi", country: "India", latitude: 28.6129, longitude: 77.2295, place_types: %w[monument heritage urban] },
      { name: "Chandni Chowk", city: "Old Delhi", state: "Delhi", country: "India", latitude: 28.6506, longitude: 77.2334, place_types: %w[market street food] },
      { name: "Hauz Khas Village", city: "New Delhi", state: "Delhi", country: "India", latitude: 28.5494, longitude: 77.2001, place_types: %w[urban heritage cafe] },

      # Himachal Pradesh
      { name: "Mall Road Shimla", city: "Shimla", state: "Himachal Pradesh", country: "India", latitude: 31.1048, longitude: 77.1734, place_types: %w[promenade hill urban] },
      { name: "Old Manali", city: "Manali", state: "Himachal Pradesh", country: "India", latitude: 32.2432, longitude: 77.1892, place_types: %w[village hill nature] },
      { name: "Dharamshala McLeod Ganj", city: "Dharamshala", state: "Himachal Pradesh", country: "India", latitude: 32.2426, longitude: 76.3213, place_types: %w[hill monastery heritage] },
      { name: "Spiti Valley", city: "Kaza", state: "Himachal Pradesh", country: "India", latitude: 32.2277, longitude: 78.0721, place_types: %w[valley mountain monastery] },

      # Northeast
      { name: "Cherrapunji Living Root Bridges", city: "Cherrapunji", state: "Meghalaya", country: "India", latitude: 25.2700, longitude: 91.7300, place_types: %w[nature trekking forest] },
      { name: "Kaziranga National Park", city: "Kaziranga", state: "Assam", country: "India", latitude: 26.5775, longitude: 93.1711, place_types: %w[wildlife nature park] },

      # West India
      { name: "Gateway of India", city: "Mumbai", state: "Maharashtra", country: "India", latitude: 18.9220, longitude: 72.8347, place_types: %w[monument heritage waterfront] },
      { name: "Bandra-Worli Sea Link", city: "Mumbai", state: "Maharashtra", country: "India", latitude: 19.0300, longitude: 72.8200, place_types: %w[bridge urban waterfront] },
      { name: "Rann of Kutch", city: "Kutch", state: "Gujarat", country: "India", latitude: 23.7337, longitude: 69.8597, place_types: %w[desert landscape nature] },
      { name: "Pondicherry French Quarter", city: "Pondicherry", state: "Puducherry", country: "India", latitude: 11.9340, longitude: 79.8306, place_types: %w[heritage street colonial] },

      # Ladakh / J&K
      { name: "Pangong Tso", city: "Leh", state: "Ladakh", country: "India", latitude: 33.7595, longitude: 78.6650, place_types: %w[lake mountain landscape] },
      { name: "Leh Palace", city: "Leh", state: "Ladakh", country: "India", latitude: 34.1642, longitude: 77.5850, place_types: %w[palace heritage mountain] },
      { name: "Dal Lake", city: "Srinagar", state: "Jammu & Kashmir", country: "India", latitude: 34.0837, longitude: 74.8600, place_types: %w[lake waterfront boat] },
    ]

    created = 0
    locations.each do |data|
      Location.find_or_create_by!(name: data[:name]) do |loc|
        loc.assign_attributes(data)
        created += 1
      end
    end

    puts "Seeded #{created} new locations (#{Location.count} total)"
  end
end
