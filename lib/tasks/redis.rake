namespace :redis do
  desc "Initialize Redis bitmaps for all ticket types"
  task initialize_bitmaps: :environment do
    TicketType.find_each do |ticket_type|
      Services::Inventory::BitmapReserve.initialize_bitmap(
        ticket_type_id: ticket_type.id,
        allocation: ticket_type.allocation
      )
      puts "Initialized bitmap for ticket type #{ticket_type.id} (#{ticket_type.name})"
    end
  end
end

