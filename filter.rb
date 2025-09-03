# filter.rb
#
# Filter: bekommt Array<Hash> und wendet Filterregeln an

require 'date'

class Filter
  # Kunden die herausgefiltert werden sollen
  FILTERED_CUSTOMERS = ['sgh', 'lmu', 'ccclmu'].freeze
  
  def self.apply(data)
    # Erst filtern
    filtered_data = data.reject do |row|
      # Filter 0: Fehlerhafte Zeilen mit "Anzahl" o.ä. herausfiltern
      knr = row[:knr]&.to_s&.strip
      invalid_row = knr.nil? || knr.empty? || knr.downcase.include?('anzahl') || !knr.match?(/^\d+$/)
      
      # Filter 1: Kunde steht in der Blacklist
      customer = row[:kunde]&.to_s&.downcase&.strip
      customer_filtered = FILTERED_CUSTOMERS.include?(customer)
      
      # Filter 2: Anmerkung enthält das Wort "Inkasso" (case-insensitive)
      anmerkung = row[:anmerkung]&.to_s&.downcase
      inkasso_filtered = anmerkung&.include?('inkasso')
      
      # Filter 3: Anmerkung enthält das Wort "Mahnstop" (case-insensitive)
      mahnstop_filtered = anmerkung&.include?('mahnstop')
      
      # Datensatz wird herausgefiltert wenn einer der Filter zutrifft
      invalid_row || customer_filtered || inkasso_filtered || mahnstop_filtered
    end
    
    # Fällig Am mit letztem Datum aus Anmerkung aktualisieren
    updated_data = filtered_data.map do |row|
      updated_row = row.dup
      
      # Letztes Datum aus Anmerkung extrahieren
      last_date = extract_last_date_from_anmerkung(row[:anmerkung])
      
      # Fällig Am ersetzen falls Datum in Anmerkung gefunden wurde
      if last_date
        updated_row[:faellig_am] = last_date.strftime('%d.%m.%Y')
      end
      
      updated_row
    end
    
    # Sortieren nur nach Fällig Am
    updated_data.sort do |a, b|
      date_a = parse_date(a[:faellig_am])
      date_b = parse_date(b[:faellig_am])
      date_a <=> date_b
    end
  end
  
  private
  
  # Extrahiert das letzte Datum aus der Anmerkung
  def self.extract_last_date_from_anmerkung(anmerkung_text)
    return nil if anmerkung_text.nil? || anmerkung_text.to_s.strip.empty?
    
    text = anmerkung_text.to_s
    dates = []
    
    # Verschiedene Datumsmuster suchen (ohne yyyymmdd Format)
    date_patterns = [
      { pattern: /\b(\d{1,2})\.(\d{1,2})\.(\d{4})\b/, format: :dmy },     # dd.mm.yyyy
      { pattern: /\b(\d{4})\.(\d{1,2})\.(\d{1,2})\b/, format: :ymd },     # yyyy.mm.dd
      { pattern: /\b(\d{4})-(\d{1,2})-(\d{1,2})\b/, format: :ymd },       # yyyy-mm-dd
      { pattern: /\b(\d{1,2})\/(\d{1,2})\/(\d{4})\b/, format: :dmy }      # dd/mm/yyyy
    ]
    
    date_patterns.each do |pattern_info|
      text.scan(pattern_info[:pattern]) do |match|
        begin
          case pattern_info[:format]
          when :dmy  # dd.mm.yyyy oder dd/mm/yyyy
            day, month, year = match[0].to_i, match[1].to_i, match[2].to_i
            dates << Date.new(year, month, day)
          when :ymd  # yyyy.mm.dd oder yyyy-mm-dd
            year, month, day = match[0].to_i, match[1].to_i, match[2].to_i
            dates << Date.new(year, month, day)
          end
        rescue ArgumentError
          # Ungültiges Datum ignorieren
          next
        end
      end
    end
    
    # Letztes (neuestes) Datum zurückgeben
    dates.max
  end
  
  # Hilfsmethode um verschiedene Datumsformate zu parsen
  def self.parse_date(date_string)
    return Date.new(1900, 1, 1) if date_string.nil? || date_string.to_s.strip.empty? || date_string.to_s.strip == '- -'
    
    date_str = date_string.to_s.strip
    
    # Verschiedene Datumsformate versuchen
    date_formats = [
      '%d.%m.%Y',    # 10.03.2022
      '%Y-%m-%d',    # 2022-03-10
      '%d/%m/%Y',    # 10/03/2022
      '%m/%d/%Y'     # 03/10/2022
    ]
    
    date_formats.each do |format|
      begin
        return Date.strptime(date_str, format)
      rescue ArgumentError
        next
      end
    end
    
    # Fallback: ungültiges Datum ganz ans Ende
    Date.new(9999, 12, 31)
  end
end