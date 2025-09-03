# html_generator.rb
#
# HtmlGenerator: bekommt Array<Hash> und erzeugt eine HTML-Datei mit externen CSS/JS

require 'json'

OUTPUT_DIR  = "/tmp/transact"
OUTPUT_FILE = "mahnungen.html"

class HtmlGenerator
  def self.generate(data, filename = nil)
    # Verzeichnis sicherstellen
    Dir.mkdir(OUTPUT_DIR) unless Dir.exist?(OUTPUT_DIR)

    # Dateiname bestimmen
    file = filename || File.join(OUTPUT_DIR, OUTPUT_FILE)

    # CSS und JS Dateien erstellen
    create_css_file
    create_js_file

    # HTML-Inhalt generieren
    html_content = build_html(data)

    File.open(file, "w") do |f|
      f.puts html_content
    end

    file # gibt den Pfad zurück
  end

  private

  def self.create_css_file
    css_file = File.join(OUTPUT_DIR, "styles.css")
    File.open(css_file, "w") do |f|
      f.puts File.read(File.join(File.dirname(__FILE__), "styles.css"))
    end
  end

  def self.create_js_file
    js_file = File.join(OUTPUT_DIR, "script.js")
    File.open(js_file, "w") do |f|
      f.puts File.read(File.join(File.dirname(__FILE__), "script.js"))
    end
  end

  def self.build_html(data)
    return empty_data_html if data.empty?

    headers = data.first.keys
    # Spalten für Anzeige filtern und in gewünschter Reihenfolge anordnen (ohne endkunde, datum, rate, anmerkung)
    display_headers = [:knr, :belegnummer, :kunde, :beleg_datum, :faellig_am, :rechnungs_betrag, :mahn_stufe]
    # Nur vorhandene Spalten beibehalten
    display_headers = display_headers.select { |h| headers.include?(h) }
    timestamp = Time.now.strftime("%d.%m.%Y %H:%M")

    # Excel-Datei Info bestimmen
    excel_info = get_excel_file_info()

    <<~HTML
      <!DOCTYPE html>
      <html lang="de">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Excel Datenübersicht</title>
        <link rel="stylesheet" href="styles.css?v=#{Time.now.to_i}">
      </head>
      <body>
        <div class="layout-container">
          <!-- Bereich A: Header mit Bedienerkürzel -->
          <header class="header-area">
            <div class="header-content">
              <!-- Links: über B-Bereich (3 Spalten) -->
              <div class="header-left-section">
                <div class="header-col-1">
                  <span class="timestamp">Generiert am: #{timestamp}</span>
                  <span class="excel-info">#{excel_info}</span>
                </div>
                <div class="header-col-2">
                  <span class="record-count">Anzahl Datensätze: #{data.size}</span>
                </div>
                <div class="header-col-3">
                  <div class="filter-toggle">
                    <button id="show-all" class="toggle-btn active">Alle anzeigen</button>
                    <button id="show-due" class="toggle-btn">Nur fällige</button>
                  </div>
                </div>
              </div>
              
              <!-- Rechts: über C-Bereich (2 Spalten) -->
              <div class="header-right-section">
                <div class="operator-selection">
                  <label for="operator">Bearbeiter:</label>
                  <select id="operator" class="operator-select">
                    <option value="JVo">JVo</option>
                    <option value="SBa" selected>SBa</option>
                  </select>
                </div>
                <div class="poppy-container">
                  <a href="http://192.168.73.10/letsrock/pages/opos.php" class="poppy-link" target="_blank">Poppy</a>
                </div>
              </div>
            </div>
          </header>

          <!-- Hauptbereich mit B und C -->
          <main class="main-area">
            <!-- Bereich B: Datensätze (Tabelle) -->
            <section class="data-area">
              <div class="table-container">
                <table id="data-table">
                  <thead>
                    <tr>
                      <th>Nr.</th>
                      #{display_headers.map { |h| 
                        header_name = escape_html(header_display_name(h))
                        tooltip = get_header_tooltip(h)
                        tooltip_attr = tooltip ? " title=\"#{tooltip}\"" : ""
                        "<th#{get_column_class(h)}#{tooltip_attr}>#{header_name}</th>"
                      }.join("\n                      ")}
                    </tr>
                  </thead>
                  <tbody>
                    #{build_table_rows(data, headers, display_headers)}
                  </tbody>
                </table>
              </div>
            </section>

            <!-- Bereich C: Textbausteine -->
            <section class="textblocks-area">
              <div class="textblocks-container">
                <h3>Textbausteine</h3>
                <div class="textblock-info">
                  <p>Wählen Sie einen Datensatz aus, um Textbausteine zu generieren.</p>
                </div>
                <div id="textblocks-content" class="textblocks-list hidden">
                  <!-- Textbausteine werden hier dynamisch eingefügt -->
                </div>
              </div>
            </section>
          </main>
        </div>

        <script src="script.js"></script>
      </body>
      </html>
    HTML
  end

  def self.build_table_rows(data, headers, display_headers)
    current_date = Time.now.strftime("%Y-%m-%d")
    
    data.map.with_index do |row, index|
      # Nur Display-Spalten für Tabelle, aber alle Daten für JSON
      display_data = display_headers.map { |h| 
        if h == :rechnungs_betrag
          cell_value = format_cell_value(row[h])
          "<span class=\"currency\">#{escape_html(cell_value)}</span>"
        elsif h == :kunde
          # Kunde zweizeilig mit Endkunde
          kunde = escape_html(format_cell_value(row[h]))
          endkunde = escape_html(format_cell_value(row[:endkunde]))
          if endkunde.empty? || endkunde == "- -" || endkunde == "--"
            kunde
          else
            "#{kunde}<br><small class=\"endkunde\">#{endkunde}</small>"
          end
        elsif h == :mahn_stufe
          # Mahnstufe nur als Zahl
          escape_html(format_mahn_stufe(row[h]))
        elsif h == :belegnummer
          # Belegnummer klickbar für Copy-to-Clipboard
          cell_value = format_cell_value(row[h])
          "<span class=\"rnr-clickable\" onclick=\"copyToClipboard('#{escape_html(cell_value).gsub("'", "\\'")}')\" title=\"Klicken zum Kopieren\">#{escape_html(cell_value)}</span>"
        else
          cell_value = format_cell_value(row[h])
          escape_html(cell_value)
        end
      }
      
      # Prüfen ob Datensatz fällig ist
      is_due = is_row_due?(row[:faellig_am], current_date)
      due_class = is_due ? "due" : "not-due"
      
      row_json = row.to_json.gsub('"', '&quot;')
      
      "<tr class=\"data-row #{due_class}\" data-row-index=\"#{index}\" data-row-data=\"#{row_json}\" data-is-due=\"#{is_due}\">\n" +
      "                  <td class=\"row-number\">#{index + 1}</td>\n" +
      "                  #{display_data.map.with_index { |cell, idx| 
        header = display_headers[idx]
        cell_class = header == :rechnungs_betrag ? ' class="text-right"' : ''
        cell_class += header == :kunde ? ' kunde-cell' : ''
        "<td#{cell_class}>#{cell}</td>"
      }.join("\n                  ")}\n" +
      "                </tr>"
    end.join("\n                ")
  end

  def self.empty_data_html
    <<~HTML
      <!DOCTYPE html>
      <html lang="de">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Excel Datenübersicht</title>
        <link rel="stylesheet" href="styles.css?v=#{Time.now.to_i}">
      </head>
      <body>
        <div class="layout-container">
          <!-- Bereich A: Header mit Bedienerkürzel -->
          <header class="header-area">
            <div class="header-content">
              <div class="header-left">
                <span class="timestamp">Generiert am: #{Time.now.strftime("%d.%m.%Y %H:%M")}</span>
                <span class="record-count">Keine Daten</span>
              </div>
              <div class="header-center">
                <div class="filter-toggle">
                  <button id="show-all" class="toggle-btn active">Alle anzeigen</button>
                  <button id="show-due" class="toggle-btn">Nur fällige</button>
                </div>
              </div>
              <div class="header-right">
                <div class="operator-selection">
                  <label for="operator">Bearbeiter:</label>
                  <select id="operator" class="operator-select">
                    <option value="JVo">JVo</option>
                    <option value="SBa" selected>SBa</option>
                  </select>
                </div>
                <div class="poppy-container">
                  <a href="http://192.168.73.10/letsrock/pages/opos.php" class="poppy-link" target="_blank">Poppy</a>
                </div>
              </div>
            </div>
          </header>
          
          <!-- Hauptbereich -->
          <main class="main-area">
            <section class="data-area">
              <div class="empty-message">
                <h2>Keine Daten verfügbar</h2>
                <p>Es wurden keine Daten zum Anzeigen gefunden.</p>
              </div>
            </section>
            
            <section class="textblocks-area">
              <div class="textblocks-container">
                <h3>Textbausteine</h3>
                <div class="textblock-info">
                  <p>Keine Daten verfügbar.</p>
                </div>
              </div>
            </section>
          </main>
        </div>
        <script src="script.js"></script>
      </body>
      </html>
    HTML
  end

  # Hilfsmethoden für Formatierung und Escaping
  def self.escape_html(text)
    return "" if text.nil?
    text.to_s
        .gsub("&", "&amp;")
        .gsub("<", "&lt;")
        .gsub(">", "&gt;")
        .gsub('"', "&quot;")
        .gsub("'", "&#39;")
  end

  def self.format_cell_value(value)
    return "" if value.nil? || value.to_s.strip.empty?
    
    case value
    when Numeric
      # Zahlen mit 2 Nachkommastellen formatieren
      sprintf("%.2f", value.to_f)
    when Date, Time, DateTime
      value.strftime("%d.%m.%Y")
    else
      value.to_s.strip
    end
  end

  def self.format_mahn_stufe(value)
    return "" if value.nil? || value.to_s.strip.empty?
    
    # Nur die Zahl extrahieren
    text = value.to_s.strip
    # Suche nach Zahlen im Text
    match = text.match(/(\d+)/)
    match ? match[1] : ""
  end

  def self.get_column_class(header)
    # CSS-Klasse für rechtsbündige Spalten
    if header == :rechnungs_betrag
      ' class="text-right"'
    else
      ''
    end
  end

  def self.get_header_tooltip(header)
    # Tooltips für Header-Erklärungen
    case header
    when :faellig_am
      "Zahlungsziel"
    else
      nil
    end
  end

  def self.get_excel_file_info()
    begin
      # Versuche die neueste Excel-Datei zu finden
      files = Dir[File.join(DATA_DIR, "OPList*.xlsx")]
      if files.empty?
        return "Excel: Keine Datei gefunden"
      end
      
      newest_file = files.max_by { |f| File.mtime(f) }
      file_name = File.basename(newest_file, ".xlsx")
      file_time = File.mtime(newest_file).strftime("%d.%m.%Y %H:%M")
      
      "Excel: #{file_name} (#{file_time})"
    rescue
      "Excel: Info nicht verfügbar"
    end
  end

  def self.is_row_due?(faellig_am, current_date)
    return false if faellig_am.nil? || faellig_am.to_s.strip.empty? || faellig_am.to_s.strip == '- -'
    
    begin
      # Fällig Am Datum parsen
      due_date = parse_date_for_comparison(faellig_am)
      current = Date.strptime(current_date, '%Y-%m-%d')
      
      # Fällig wenn Datum kleiner/gleich heute ist
      due_date <= current
    rescue
      false
    end
  end

  def self.parse_date_for_comparison(date_string)
    date_str = date_string.to_s.strip
    
    # Verschiedene Formate versuchen
    formats = ['%d.%m.%Y', '%Y-%m-%d', '%d/%m/%Y']
    
    formats.each do |format|
      begin
        return Date.strptime(date_str, format)
      rescue ArgumentError
        next
      end
    end
    
    # Fallback: sehr altes Datum (gilt als fällig)
    Date.new(1900, 1, 1)
  end

  def self.header_display_name(header_key)
    # Spezielle Behandlung für bestimmte Header
    case header_key
    when :rechnungs_betrag
      "Betrag"
    when :knr
      "KdNr"
    when :belegnummer
      "RNr"
    when :kunde
      "Kunde / Endkunde"
    when :beleg_datum
      "von"
    when :faellig_am
      "Z-Ziel" # Zahlungsziel
    when :mahn_stufe
      "M-Stufe"
    else
      header_key.to_s
                .gsub("_", " ")
                .split(" ")
                .map(&:capitalize)
                .join(" ")
    end
  end
end