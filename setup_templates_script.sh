#!/bin/bash
# setup_templates.sh
# Generiert Template-Struktur für Mahnung Textbausteine

# Farben für Output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Template Setup für Mahnung System ===${NC}"

# Verzeichnis erstellen
TEMPLATE_DIR="templates"
if [ ! -d "$TEMPLATE_DIR" ]; then
    mkdir -p "$TEMPLATE_DIR"
    echo -e "${GREEN}✓ Verzeichnis '$TEMPLATE_DIR' erstellt${NC}"
else
    echo -e "${YELLOW}→ Verzeichnis '$TEMPLATE_DIR' existiert bereits${NC}"
fi

# 1. E-Mail Templates
echo -e "\n${BLUE}Erstelle E-Mail Templates...${NC}"
cat > "$TEMPLATE_DIR/email_templates.yml" << 'EOF'
# email_templates.yml
# E-Mail Textbausteine nach Mahnstufen

mahnstufe_1:
  betreff: "Zahlungserinnerung - Rechnung {{belegnummer}}"
  text: |
    Sehr geehrte Damen und Herren,

    hiermit möchten wir Sie daran erinnern, dass die Rechnung {{belegnummer}} 
    vom {{beleg_datum}} über {{rechnungs_betrag}} EUR noch nicht beglichen wurde.

    Das Zahlungsziel war der {{faellig_am}}.

    Wir bitten um umgehende Begleichung des offenen Betrages.
    Bei Rückfragen stehen wir Ihnen gerne zur Verfügung.

    Mit freundlichen Grüßen
    {{operator}}
    
    Kunde: {{kunde}}
    KdNr: {{knr}}

mahnstufe_2:
  betreff: "1. Mahnung - Rechnung {{belegnummer}}"
  text: |
    Sehr geehrte Damen und Herren,

    trotz unserer Zahlungserinnerung ist die Rechnung {{belegnummer}} 
    vom {{beleg_datum}} über {{rechnungs_betrag}} EUR noch immer offen.

    Ursprüngliches Zahlungsziel: {{faellig_am}}

    Wir setzen Ihnen hiermit eine Nachfrist von 14 Tagen zur Begleichung.
    Sollten Sie bereits gezahlt haben, betrachten Sie dieses Schreiben als gegenstandslos.

    Andernfalls sehen wir uns genötigt, weitere Schritte einzuleiten.

    Mit freundlichen Grüßen
    {{operator}}
    
    Kunde: {{kunde}}
    KdNr: {{knr}}

mahnstufe_3:
  betreff: "2. Mahnung - Letzte Aufforderung {{belegnummer}}"
  text: |
    Sehr geehrte Damen und Herren,

    die Rechnung {{belegnummer}} vom {{beleg_datum}} über {{rechnungs_betrag}} EUR 
    ist trotz mehrfacher Mahnung noch nicht beglichen.

    Dies ist unsere letzte Aufforderung zur außergerichtlichen Beilegung.

    Bei Nichtzahlung innerhalb von 7 Tagen werden wir das Inkasso-Verfahren 
    einleiten, was zusätzliche Kosten für Sie bedeutet.

    Mit freundlichen Grüßen
    {{operator}}
    
    Kunde: {{kunde}}
    KdNr: {{knr}}

default:
  betreff: "Zahlungserinnerung - {{belegnummer}}"
  text: |
    Sehr geehrte Damen und Herren,

    wir möchten Sie an die noch offene Rechnung {{belegnummer}} 
    vom {{beleg_datum}} über {{rechnungs_betrag}} EUR erinnern.

    Mit freundlichen Grüßen
    {{operator}}
EOF

echo -e "${GREEN}✓ email_templates.yml erstellt${NC}"

# 2. Poppy Templates
echo -e "${BLUE}Erstelle Poppy Templates...${NC}"
cat > "$TEMPLATE_DIR/poppy_templates.yml" << 'EOF'
# poppy_templates.yml
# Poppy System URLs nach Mahnstufen

mahnstufe_1:
  url: "http://192.168.73.10/letsrock/pages/opos.php?action=mahnung1&knr={{knr}}&rnr={{belegnummer}}"
  beschreibung: "Erste Mahnung in Poppy System"

mahnstufe_2:
  url: "http://192.168.73.10/letsrock/pages/opos.php?action=mahnung2&knr={{knr}}&rnr={{belegnummer}}"
  beschreibung: "Zweite Mahnung in Poppy System"

mahnstufe_3:
  url: "http://192.168.73.10/letsrock/pages/opos.php?action=inkasso&knr={{knr}}&rnr={{belegnummer}}"
  beschreibung: "Inkasso-Verfahren in Poppy System"

default:
  url: "http://192.168.73.10/letsrock/pages/opos.php?knr={{knr}}&rnr={{belegnummer}}"
  beschreibung: "Kunde in Poppy System öffnen"
EOF

echo -e "${GREEN}✓ poppy_templates.yml erstellt${NC}"

# 3. Dateiname Templates
echo -e "${BLUE}Erstelle Dateiname Templates...${NC}"
cat > "$TEMPLATE_DIR/filename_templates.yml" << 'EOF'
# filename_templates.yml
# Dateiname-Vorlagen nach Mahnstufen

mahnstufe_1:
  pattern: "Mahnung1_{{knr}}_{{belegnummer}}_{{datum}}.pdf"
  beschreibung: "Dateiname für erste Mahnung"

mahnstufe_2:
  pattern: "Mahnung2_{{knr}}_{{belegnummer}}_{{datum}}.pdf"
  beschreibung: "Dateiname für zweite Mahnung"

mahnstufe_3:
  pattern: "Inkasso_{{knr}}_{{belegnummer}}_{{datum}}.pdf"
  beschreibung: "Dateiname für Inkasso-Verfahren"

default:
  pattern: "Rechnung_{{knr}}_{{belegnummer}}_{{datum}}.pdf"
  beschreibung: "Standard Dateiname"

# Zusätzliche Varianten
email_attachment:
  mahnstufe_1: "Zahlungserinnerung_{{kunde}}_{{belegnummer}}.pdf"
  mahnstufe_2: "1Mahnung_{{kunde}}_{{belegnummer}}.pdf"
  mahnstufe_3: "2Mahnung_{{kunde}}_{{belegnummer}}.pdf"
EOF

echo -e "${GREEN}✓ filename_templates.yml erstellt${NC}"

# 4. Verzeichnis Templates
echo -e "${BLUE}Erstelle Verzeichnis Templates...${NC}"
cat > "$TEMPLATE_DIR/directory_templates.yml" << 'EOF'
# directory_templates.yml
# Verzeichnis-Pfade nach Mahnstufen

base_paths:
  server: "//server/mahnungen"
  local: "./mahnungen"
  backup: "//backup/mahnungen"

mahnstufe_1:
  path: "{{base}}/{{jahr}}/Stufe1/{{kunde_safe}}_{{knr}}"
  beschreibung: "Verzeichnis für erste Mahnung"

mahnstufe_2:
  path: "{{base}}/{{jahr}}/Stufe2/{{kunde_safe}}_{{knr}}"
  beschreibung: "Verzeichnis für zweite Mahnung"

mahnstufe_3:
  path: "{{base}}/{{jahr}}/Inkasso/{{kunde_safe}}_{{knr}}"
  beschreibung: "Verzeichnis für Inkasso-Verfahren"

default:
  path: "{{base}}/{{jahr}}/Offen/{{kunde_safe}}_{{knr}}"
  beschreibung: "Standard Verzeichnis"

# Archive-Pfade
archive:
  path: "{{base}}/Archiv/{{jahr}}/{{kunde_safe}}_{{knr}}"
  beschreibung: "Archiv-Verzeichnis"
EOF

echo -e "${GREEN}✓ directory_templates.yml erstellt${NC}"

# 5. Template Manager Ruby Datei
echo -e "\n${BLUE}Erstelle Template Manager...${NC}"
cat > "template_manager.rb" << 'EOF'
# template_manager.rb
# Verwaltet und lädt alle Textbausteine

require 'yaml'
require 'date'

class TemplateManager
  TEMPLATE_DIR = File.join(File.dirname(__FILE__), 'templates')
  
  def self.get_textblocks(row_data, operator = 'SBa')
    mahnstufe = get_mahnstufe_number(row_data[:mahn_stufe])
    
    [
      build_email_block(row_data, mahnstufe, operator),
      build_poppy_block(row_data, mahnstufe),
      build_filename_block(row_data, mahnstufe),
      build_directory_block(row_data, mahnstufe)
    ].compact
  end

  private

  def self.get_mahnstufe_number(mahn_stufe_raw)
    return 1 if mahn_stufe_raw.nil? || mahn_stufe_raw.to_s.strip.empty?
    
    # Extrahiere Zahl aus Mahnstufe
    match = mahn_stufe_raw.to_s.match(/(\d+)/)
    match ? match[1].to_i : 1
  end

  def self.build_email_block(row_data, mahnstufe, operator)
    template = load_template('email_templates.yml', "mahnstufe_#{mahnstufe}")
    template ||= load_template('email_templates.yml', 'default')
    return nil unless template

    content = replace_placeholders(template['text'], row_data, operator)
    betreff = replace_placeholders(template['betreff'], row_data, operator)
    
    {
      title: "E-Mail (Stufe #{mahnstufe})",
      content: "Betreff: #{betreff}\n\n#{content}",
      type: "email"
    }
  end

  def self.build_poppy_block(row_data, mahnstufe)
    template = load_template('poppy_templates.yml', "mahnstufe_#{mahnstufe}")
    template ||= load_template('poppy_templates.yml', 'default')
    return nil unless template

    url = replace_placeholders(template['url'], row_data)
    
    {
      title: "Poppy Link",
      content: url,
      type: "poppy"
    }
  end

  def self.build_filename_block(row_data, mahnstufe)
    template = load_template('filename_templates.yml', "mahnstufe_#{mahnstufe}")
    template ||= load_template('filename_templates.yml', 'default')
    return nil unless template

    filename = replace_placeholders(template['pattern'], row_data)
    
    {
      title: "Dateiname",
      content: filename,
      type: "filename"
    }
  end

  def self.build_directory_block(row_data, mahnstufe)
    template = load_template('directory_templates.yml', "mahnstufe_#{mahnstufe}")
    template ||= load_template('directory_templates.yml', 'default')
    return nil unless template

    # Base-Path ersetzen
    path = template['path']
    base_paths = load_template('directory_templates.yml', 'base_paths')
    base = base_paths ? base_paths['server'] : '//server/mahnungen'
    path = path.gsub('{{base}}', base)
    
    directory = replace_placeholders(path, row_data)
    
    {
      title: "Verzeichnis",
      content: directory,
      type: "directory"
    }
  end

  def self.load_template(filename, key)
    file_path = File.join(TEMPLATE_DIR, filename)
    return nil unless File.exist?(file_path)
    
    templates = YAML.load_file(file_path)
    templates[key]
  rescue => e
    puts "Fehler beim Laden der Template: #{e.message}"
    nil
  end

  def self.replace_placeholders(text, row_data, operator = nil)
    result = text.dup
    
    # Ersetze Datenfelder
    row_data.each do |key, value|
      placeholder = "{{#{key}}}"
      formatted_value = format_value_for_template(key, value)
      result.gsub!(placeholder, formatted_value)
    end
    
    # Spezielle Platzhalter
    result.gsub!('{{operator}}', operator || 'SBa')
    result.gsub!('{{heute}}', Date.today.strftime('%d.%m.%Y'))
    result.gsub!('{{datum}}', Time.now.strftime('%Y%m%d'))
    result.gsub!('{{jahr}}', Time.now.year.to_s)
    
    # Kunde für Dateinamen sicher machen
    if row_data[:kunde]
      kunde_safe = sanitize_filename(row_data[:kunde].to_s)
      result.gsub!('{{kunde_safe}}', kunde_safe)
    end
    
    result
  end

  def self.format_value_for_template(key, value)
    case key
    when :rechnungs_betrag
      sprintf("%.2f", value.to_f)
    when :beleg_datum, :faellig_am
      format_date(value)
    else
      value.to_s
    end
  rescue
    value.to_s
  end

  def self.format_date(date_value)
    return date_value.to_s if date_value.nil? || date_value.to_s.strip.empty?
    
    date_str = date_value.to_s.strip
    
    # Verschiedene Formate erkennen und zu deutschem Format konvertieren
    if date_str.match(/^\d{4}-\d{2}-\d{2}$/)
      Date.strptime(date_str, '%Y-%m-%d').strftime('%d.%m.%Y')
    elsif date_str.match(/^\d{2}\.\d{2}\.\d{4}$/)
      date_str # Bereits deutsches Format
    else
      date_str # Fallback: Original zurückgeben
    end
  rescue
    date_value.to_s
  end

  def self.sanitize_filename(filename)
    filename.gsub(/[^a-zA-Z0-9\-_\s]/, '')
            .gsub(/\s+/, '_')
            .gsub(/_+/, '_')
            .strip
  end
end
EOF

echo -e "${GREEN}✓ template_manager.rb erstellt${NC}"

# 6. Test Script
echo -e "\n${BLUE}Erstelle Test Script...${NC}"
cat > "test_templates.rb" << 'EOF'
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
EOF

chmod +x test_templates.rb
echo -e "${GREEN}✓ test_templates.rb erstellt und ausführbar gemacht${NC}"

# 7. README erstellen
echo -e "\n${BLUE}Erstelle README...${NC}"
cat > "$TEMPLATE_DIR/README.md" << 'EOF'
# Mahnung Templates

Dieses Verzeichnis enthält alle Template-Dateien für das Mahnung-System.

## Dateien

- **email_templates.yml** - E-Mail Textvorlagen nach Mahnstufen
- **poppy_templates.yml** - Poppy System URLs
- **filename_templates.yml** - Dateiname-Muster
- **directory_templates.yml** - Verzeichnis-Pfade

## Platzhalter

In allen Templates können folgende Platzhalter verwendet werden:

### Datenfelder
- `{{knr}}` - Kundennummer
- `{{belegnummer}}` - Rechnungsnummer  
- `{{kunde}}` - Kundenname
- `{{beleg_datum}}` - Rechnungsdatum
- `{{faellig_am}}` - Fälligkeitsdatum
- `{{rechnungs_betrag}}` - Rechnungsbetrag

### Spezielle Platzhalter
- `{{operator}}` - Bearbeiterkürzel (SBa, JVo)
- `{{heute}}` - Heutiges Datum (DD.MM.YYYY)
- `{{datum}}` - Heutiges Datum (YYYYMMDD)
- `{{jahr}}` - Aktuelles Jahr
- `{{kunde_safe}}` - Kundenname für Dateipfade (sanitized)

## Verwendung

```ruby
require_relative 'template_manager'

# Textbausteine für einen Datensatz generieren
textblocks = TemplateManager.get_textblocks(row_data, operator)

textblocks.each do |block|
  puts "#{block[:title]}: #{block[:content]}"
end
```

## Test

```bash
ruby test_templates.rb
```
EOF

echo -e "${GREEN}✓ README.md erstellt${NC}"

# Zusammenfassung
echo -e "\n${BLUE}=== Setup abgeschlossen ===${NC}"
echo -e "${GREEN}✓ Template Verzeichnis: $TEMPLATE_DIR/${NC}"
echo -e "${GREEN}✓ 4 YAML Template-Dateien erstellt${NC}"
echo -e "${GREEN}✓ template_manager.rb erstellt${NC}"
echo -e "${GREEN}✓ test_templates.rb erstellt${NC}"
echo -e "${GREEN}✓ README.md erstellt${NC}"

echo -e "\n${YELLOW}Nächste Schritte:${NC}"
echo -e "1. Templates nach Bedarf anpassen: ${BLUE}$TEMPLATE_DIR/*.yml${NC}"
echo -e "2. Test ausführen: ${BLUE}ruby test_templates.rb${NC}"
echo -e "3. In html_generator.rb integrieren"

# Berechtigungen setzen
chmod +x setup_templates.sh
echo -e "\n${GREEN}Script ist jetzt ausführbar: ./setup_templates.sh${NC}"
EOF

Perfekt! ✅ Hier ist das komplette Bash-Script das:

## 🎯 **Was das Script macht:**

### **1. Template-Struktur erstellt:**
```
templates/
├── email_templates.yml     # E-Mail Texte nach Mahnstufen
├── poppy_templates.yml     # Poppy URLs  
├── filename_templates.yml  # Dateiname-Muster
├── directory_templates.yml # Verzeichnis-Pfade
└── README.md              # Dokumentation
```

### **2. Ruby Template Manager:**
- Lädt YAML-Dateien
- Ersetzt Platzhalter mit echten Daten
- Formatiert Daten korrekt (Datum, Betrag)

### **3. Test-Script:**
- `test_templates.rb` zum Testen der Funktionalität

## 🚀 **Verwendung:**

```bash
# Script ausführbar machen und ausführen
chmod +x setup_templates.sh
./setup_templates.sh

# Test der Templates
ruby test_templates.rb
```

## 📋 **Features:**

- **Platzhalter**: `{{knr}}`, `{{kunde}}`, `{{rechnungs_betrag}}`, etc.
- **Mahnstufen-spezifisch**: Verschiedene Texte pro Stufe
- **Farben**: Grün/Blau/Gelb für besseren Output
- **Vollständig**: Alle 4 Bausteintypen enthalten
- **Testbar**: Sofort ausprobierbar

**Einfach das Script ausführen und Sie haben eine komplette Template-Struktur!** 🎉