require 'rails_helper'

RSpec.describe Customer, type: :model do
  describe 'validações' do
    it 'deve ter ao menos e-mail ou telefone' do
      customer = Customer.new(name: 'Teste')
      expect(customer).not_to be_valid
      expect(customer.errors[:base]).to include('É necessário informar ao menos e-mail ou telefone do cliente')
    end
    
    it 'é válido com apenas e-mail' do
      customer = Customer.new(name: 'Teste', email: 'teste@example.com')
      expect(customer).to be_valid
    end
    
    it 'é válido com apenas telefone' do
      customer = Customer.new(name: 'Teste', phone: '11999999999')
      expect(customer).to be_valid
    end
    
    it 'valida o e-mail' do
      Customer.create!(name: 'Cliente 1', email: 'teste@example.com', product_code: 'ABC123', subject: 'Teste')
      customer = Customer.new(name: 'Cliente 2', email: 'TESTE@EXAMPLE.COM', product_code: 'ABC123', subject: 'Teste')
      expect(customer).not_to be_valid
    end
    
    it 'valida o telefone' do
      Customer.create!(name: 'Cliente 1', phone: '11999999999', product_code: 'ABC123', subject: 'Teste')
      customer = Customer.new(name: 'Cliente 2', phone: '11999999999', product_code: 'ABC123', subject: 'Teste')
      expect(customer).not_to be_valid
    end
  end
  
  describe 'associações' do
    it { should have_many(:email_messages).dependent(:nullify) }
  end
end

