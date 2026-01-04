# GraphiQL configuration for development
if Rails.env.development?
  GraphiQL::Rails.config.headers['Authorization'] = ->(request) { "Bearer #{request.params[:token]}" }
end

