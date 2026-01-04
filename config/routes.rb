Rails.application.routes.draw do
  if Rails.env.development?
    mount GraphiQL::Rails::Engine, at: "/graphiql", graphql_path: "/graphql"
  end
  
  post "/graphql", to: "graphql#execute"
  
  # Health check endpoint
  get "/health", to: proc { [200, {}, ["OK"]] }
end

