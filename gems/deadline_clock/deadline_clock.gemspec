# DeadlineClock gemspec / Version 0.1.0 - 20/11/2026 - Lucas Andrade
# my own small gem, it works out when a ticket is due counting only working hours
Gem::Specification.new do |spec|
  spec.name = "deadline_clock"
  spec.version = "0.1.0"
  spec.authors = [ "Lucas Andrade" ]
  spec.summary = "Works out due dates counting working hours only"
  # the gem is just the ruby files inside lib
  spec.files = Dir["lib/**/*.rb"]
  spec.require_paths = [ "lib" ]
  spec.required_ruby_version = ">= 3.2"
end
