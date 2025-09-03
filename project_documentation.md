# Excel-zu-HTML Mahnsystem

Ein Ruby-basiertes System zur automatischen Verarbeitung von Excel-Mahnungsdaten mit intelligenter Filterung, Sortierung und interaktiver HTML-Darstellung.

## 📋 Überblick

Das System liest Excel-Dateien (`.xlsx`) ein, filtert und sortiert die Daten nach spezifischen Geschäftsregeln und generiert eine professionelle, interaktive HTML-Tabelle zur Anzeige von Mahnungsdaten.

## 🏗️ Architektur

### Komponenten

```
├── reader.rb           # Excel-Datei Einlesung
├── filter.rb           # Datenfilterung und -sortierung  
├── html_generator.rb   # HTML-Generierung
├── styles.css          # Stylesheet
├── script.js           # JavaScript-Interaktivität
└── doit.rb            # Hauptsteuerung
```

## 🔧 Funktionalitäten

### 1. **Excel-Daten-Reader (reader.rb)**

- **Automatische Dateierkennung**: Findet die neueste `OPList*.xlsx` Datei im Downloads-Ordner
- **Header-Normalisierung**: Konvertiert Spaltennamen zu einheitlichen Symbol-Keys
  - Kleinschreibung
  - Leerzeichen → Unterstriche
  - Umlaute → ae, oe, ue, ss
  - Doppelte Spaltennamen werden nummeriert
- **Leere Zeilen**: Werden automatisch übersprungen

```ruby
# Beispiel Header-Transformation:
"Rechnungs Betrag" → :rechnungs_betrag
"Kunde" → :kunde
"Spalte" (doppelt) → :spalte, :spalte_2
```

### 2. **Intelligente Filterung (filter.rb)**

#### Filter-Regeln:
- **❌ Ungültige Zeilen**: KNR leer, nicht-numerisch oder "Anzahl"-Zeilen
- **❌ Kunden-Blacklist**: Definierte Problemkunden (`sgh`, `lmu`, `ccclmu`)
- **❌ Inkasso-Fälle**: Anmerkungen mit "Inkasso" (case-insensitive)
- **❌ Mahnstop**: Anmerkungen mit "Mahnstop" (case-insensitive)

#### Datum-Extraktion aus Anmerkungen:
Das System erkennt automatisch Datumsangaben in Anmerkungen und ersetzt das "Fällig Am" Datum mit dem **neuesten gefundenen Datum**.

**Unterstützte Formate:**
- `25.08.2025` (dd.mm.yyyy)
- `2025.08.25` (yyyy.mm.dd)
- `2025-08-25` (yyyy-mm-dd)
- `25/08/2025` (dd/mm/yyyy)

**Beispiel:**
```
Anmerkung: "Mahn 2 mit frist bis 13.08.2025 am 2025.08.06 SB. Mahn 3, Frist bis zum 25.08.2025."
→ Fällig Am wird auf: 25.08.2025 gesetzt
```

#### Sortierung:
- **Primär**: Nach "Fällig Am" Datum (chronologisch)

### 3. **HTML-Generierung (html_generator.rb)**

#### Spalten-Konfiguration:
```
Nr. | KNR | Belegnummer | Kunde | Endkunde | Beleg Datum | Fällig Am | Rechnungs Betrag | Mahn Stufe | Anmerkung | Datum | Rate
```

**Ausgeblendete Spalten** (nur in Detailansicht):
- `spalte`, `spalte_2`, `gutschrift`, `gezahlter_betrag`

**Spezielle Formatierung:**
- **Laufende Nummer**: Automatisch generiert (1, 2, 3...)
- **Rechnungsbetrag**: Rechtsbündig, 2 Nachkommastellen, grüne Schrift
- **Alle Zahlen**: Deutsche Formatierung mit 2 Dezimalstellen

## 🎨 Design & UI

### Farbschema:
- **Primär**: `#00273e` (Dunkelblau) - Hintergrund
- **Sekundär**: `#058331` (Grün) - Akzente, Links, Buttons
- **Tabelle**: Dunkles Theme mit grauen Abstufungen

### Layout:
```
┌─────────────────────────────────────────┐
│ HEADER: Zeitstempel | Anzahl | Poppy   │
├─────────────────────────────────────────┤
│                                         │
│           TABELLE (interaktiv)          │
│                                         │
├─────────────────────────────────────────┤
│ FOOTER: Detailansicht (dynamisch)      │
└─────────────────────────────────────────┘
```

## ⚡ Interaktive Features

### 1. **Klickbare Tabellenzeilen**
- **Hover-Effekt**: Zeile hebt sich visuell hervor
- **Auswahl**: Zeile wird mit grünem Rand markiert
- **Details**: Footer zeigt alle Spalten der ausgewählten Zeile

### 2. **Copy-to-Clipboard**
- **Belegnummer klickbar**: In der Detailansicht
- **Visuelles Feedback**: Grüne Benachrichtigung
- **Fallback**: Für ältere Browser

### 3. **Responsive Design**
- **Desktop**: Vollständige Tabelle
- **Mobile**: Horizontales Scrollen
- **Touch-optimiert**: Große Klickbereiche

### 4. **Smart Formatting**
- **Zahlen**: Deutsche Formatierung (1.234,56)
- **Daten**: DD.MM.YYYY Format
- **URLs**: Automatisch als Links
- **E-Mails**: Mailto-Links
- **Lange Texte**: Expand/Collapse Funktion

## 🚀 Verwendung

### Voraussetzungen:
```ruby
gem install roo      # Excel-Dateien lesen
```

### Ausführung:
```bash
ruby doit.rb
```

### Ablauf:
1. **Daten laden** → Neueste Excel-Datei aus Downloads
2. **Filtern** → Geschäftsregeln anwenden
3. **Sortieren** → Nach Fälligkeitsdatum
4. **HTML generieren** → Interaktive Webseite erstellen
5. **Öffnen** → `file:///tmp/transact/mahnungen.html`

## 📊 Ausgabe

### Konsole:
```
Gelesene Datensätze: 76
Gefilterte Datensätze: 45
HTML generiert: file:///tmp/transact/mahnungen.html
```

### HTML-Dateien:
- `mahnungen.html` - Hauptdatei
- `styles.css` - Stylesheet
- `script.js` - JavaScript-Funktionen

## 🔗 Integration

### Poppy-Integration:
- **Link**: `http://192.168.73.10/letsrock/pages/opos.php`
- **Zweck**: Direkter Zugang zu weiteren Tools
- **Design**: Grüner Button im Header

## 🛠️ Konfiguration

### Filter anpassen:
```ruby
# filter.rb
FILTERED_CUSTOMERS = ['sgh', 'lmu', 'ccclmu'].freeze
```

### Spalten konfigurieren:
```ruby
# html_generator.rb
display_headers = [:knr, :belegnummer, :kunde, ...]
```

### Styling ändern:
```css
/* styles.css */
:root {
  --primary-color: #00273e;
  --secondary-color: #058331;
}
```

## 📈 Geschäftslogik

### Mahnstufen-Management:
- **Automatische Datumsaktualisierung** aus Anmerkungen
- **Chronologische Sortierung** nach Fälligkeit
- **Filterung problematischer Fälle**
- **Übersichtliche Darstellung** aller relevanten Daten

### Workflow-Integration:
1. Excel-Export aus Buchhaltungssystem
2. Automatische Verarbeitung durch Ruby-Scripts  
3. Web-basierte Mahnung-Review
4. Direkte Integration mit Poppy-System

## 🏆 Vorteile

- **⚡ Schnell**: Automatische Verarbeitung großer Datenmengen
- **🎯 Präzise**: Intelligente Geschäftsregeln
- **💻 Modern**: Responsive Web-Interface
- **🔧 Flexibel**: Einfach konfigurierbar und erweiterbar
- **📱 Mobil**: Funktioniert auf allen Geräten
- **🔍 Interaktiv**: Detailansicht und Copy-Funktionen

---

*Entwickelt für effiziente Mahnungs-Verwaltung mit modernen Web-Standards.*