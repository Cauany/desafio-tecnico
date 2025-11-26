class CustomersController < ApplicationController
  def index
    @customers = Customer.recent.includes(:email_messages)
  end
end
