require 'sinatra'

class App < Sinatra::Base
  get '/frank-says' do
    'Put this in your pipe & smoke it!'
  end
end
