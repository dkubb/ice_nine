# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing nil objects
    class NilClass < NoFreeze; end
  end
end
