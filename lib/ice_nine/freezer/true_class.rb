# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing true objects
    class TrueClass < NoFreeze; end
  end
end
