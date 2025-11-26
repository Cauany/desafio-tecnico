module EmailProcessing
  class Result
    attr_reader :data, :error

    def initialize(success:, data: {}, error: nil)
      @success = success
      @data = data
      @error = error
    end

    def success?
      @success
    end

    def failure?
      !success?
    end

    def status
      success? ? :completed : :failed
    end

    def self.success(data = {})
      new(success: true, data: data)
    end

    def self.failure(message)
      new(success: false, error: message)
    end
  end
end

