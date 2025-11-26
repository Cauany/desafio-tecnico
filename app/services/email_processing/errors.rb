module EmailProcessing
  module Errors
    class Base < StandardError; end

    class UnknownParser < Base; end
    class MissingContactInformation < Base; end
  end
end

