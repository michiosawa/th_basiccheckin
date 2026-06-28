# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
User.destroy_all
User.create!(
  #  username: "admin",
  email: "admin@th.com",
  password: "password",
  password_confirmation: "password",

)

puts "✅ Admin user created successfully!"
# puts "   Username: admin"
puts "   Email: admin@th.com"
puts "   Password: password"

# Create some sample workers
Worker.destroy_all
workers = [ "安田", "行重", "小島" ]
company = "東邦電設"
workers.each do |name|
  Worker.create!(
    name: name,
    company: company,
    active: true
  )
end

puts "✅ Sample workers created successfully!"
puts "   Workers: #{workers.join(', ')}"
puts "   Company: #{company}"
