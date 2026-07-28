# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing Numeric objects
    class Numeric < NoFreeze; end
  end
end
