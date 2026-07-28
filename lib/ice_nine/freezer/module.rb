# frozen_string_literal: true

module IceNine
  class Freezer
    # Skip freezing Module objects
    class Module < NoFreeze; end
  end
end
