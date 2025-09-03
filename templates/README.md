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
