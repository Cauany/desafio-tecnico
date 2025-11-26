class UploadsController < ApplicationController
  def new
    @email_message = EmailMessage.new
  end

  def create
    @email_message = EmailMessage.new(email_message_params)
    @email_message.eml_file = params.dig(:email_message, :eml_file)

    if @email_message.save
      EmailProcessingJob.perform_later(@email_message.id)
      redirect_to processing_logs_path, notice: "Arquivo enviado. O processamento será executado em background."
    else
      flash.now[:alert] = "Não foi possível enviar o arquivo. Verifique os erros abaixo."
      render :new, status: :unprocessable_entity
    end
  end

  private

  def email_message_params
    params.require(:email_message).permit(:sender, :subject)
  end
end
