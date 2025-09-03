# doit.rb
#
# Steuerdatei: ruft Reader, Filter und HtmlGenerator auf

require_relative "reader"
require_relative "filter"
require_relative "html_generator"


if __FILE__ == $0
  # 1. Daten einlesen
  data = Reader.read
  puts "Gelesene Datensätze: #{data.size}"
  
  # 2. Daten filtern
  filtered = Filter.apply(data)
  puts "Gefilterte Datensätze: #{filtered.size}"
  
  # 3. HTML generieren
  output_file = nil #"output.html"
  output_file = HtmlGenerator.generate(filtered, output_file)
  puts "HTML generiert: file://#{output_file}"
end