class ProcessingLogsController < ApplicationController
  def index
    @processing_logs = ProcessingLog.includes(:email_message).recent
  end
end
