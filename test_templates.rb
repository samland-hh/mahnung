#!/usr/bin/env ruby
# test_templates.rb - Testet die Template-Funktionalität

require_relative 'template_manager'

# Test Daten
test_data = {
  knr: "478",
  belegnummer: "RA 202500414",
  kunde: "Zi-Mannheim",
  beleg_datum: "17.06.2025",
  faellig_am: "11.08.2025",
  rechnungs_betrag: 6902.00,
  mahn_stufe: "3"
}

puts "=== Template Test ==="
puts "Test-Daten: #{test_data}"
puts "\n" + "="*50

# Templates generieren
textblocks = TemplateManager.get_textblocks(test_data, "SBa")

textblocks.each_with_index do |block, index|
  puts "\n#{index + 1}. #{block[:title]} (#{block[:type]})"
  puts "-" * 40
  puts block[:content]
  puts "-" * 40
end

puts "\n=== Test abgeschlossen ==="
