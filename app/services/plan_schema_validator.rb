class PlanSchemaValidator
  REQUIRED_FIELDS = %w[title story_theme hook total_duration_seconds shots tags caption].freeze
  REQUIRED_SHOT_FIELDS = %w[position shot_name framing camera_movement duration_seconds].freeze

  class ValidationError < StandardError; end

  def self.validate!(data)
    new(data).validate!
  end

  def initialize(data)
    @data = data
  end

  def validate!
    validate_required_fields!
    validate_shots!
    validate_duration!
    validate_tags!
    @data
  end

  private

  def validate_required_fields!
    missing = REQUIRED_FIELDS.select { |f| @data[f].blank? }
    raise ValidationError, "Missing required fields: #{missing.join(', ')}" if missing.any?
  end

  def validate_shots!
    shots = @data["shots"]
    raise ValidationError, "shots must be an array" unless shots.is_a?(Array)
    raise ValidationError, "Need 4-12 shots, got #{shots.length}" unless shots.length.between?(4, 12)

    shots.each_with_index do |shot, i|
      missing = REQUIRED_SHOT_FIELDS.select { |f| shot[f].blank? }
      raise ValidationError, "Shot #{i + 1} missing: #{missing.join(', ')}" if missing.any?
    end
  end

  def validate_duration!
    duration = @data["total_duration_seconds"].to_i
    unless duration.between?(30, 120)
      raise ValidationError, "Duration must be 30-120 seconds, got #{duration}"
    end
  end

  def validate_tags!
    tags = @data["tags"]
    raise ValidationError, "tags must be a non-empty array" unless tags.is_a?(Array) && tags.any?
  end
end
