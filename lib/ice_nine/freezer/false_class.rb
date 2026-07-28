# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing false objects
    class FalseClass < NoFreeze; end
  end
end
