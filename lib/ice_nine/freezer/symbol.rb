# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing Symbol objects
    class Symbol < NoFreeze; end
  end
end
