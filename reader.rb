# reader.rb
#
# Liest eine .xlsx Datei (jüngste OPList*.xlsx aus DATA_DIR oder per Parameter)
# und liefert ein Array von Hashes mit normalisierten Keys.

require "roo"

DATA_DIR = File.join(ENV['HOME'], "Downloads")

class Reader
  def self.read(filename = nil)
    file = filename || newest_file
    raise "Keine XLSX Datei gefunden!" unless file && File.exist?(file)

    xlsx = Roo::Excelx.new(file)

    # Header einlesen und normalisieren
    raw_header = xlsx.row(1).map { |h| h.to_s.strip }
    p header = normalize_headers(raw_header)

    # Datenzeilen in Hashes umwandeln
    rows = []
    (2..xlsx.last_row).each do |i|
      row = xlsx.row(i)
      next if row.all? { |c| c.nil? || c.to_s.strip.empty? } # leere Zeilen überspringen
      rows << header.zip(row).to_h
    end

    rows
  end

  private

  # finde jüngste OPList*.xlsx Datei in DATA_DIR
  def self.newest_file
    files = Dir[File.join(DATA_DIR, "OPList*.xlsx")]
    files.max_by { |f| File.mtime(f) }
  end

  # Header normalisieren und doppelte behandeln
  def self.normalize_headers(headers)
    seen = Hash.new(0)
    headers.map.with_index do |h, idx|
      key = normalize_key(h.empty? ? "spalte" : h)
      seen[key] += 1
      seen[key] > 1 ? :"#{key}_#{seen[key]}" : key
    end
  end

  # einzelne Keys normalisieren
  def self.normalize_key(str)
    str = str.downcase
    str = str.gsub("ä", "ae").gsub("ö", "oe").gsub("ü", "ue").gsub("ß", "ss")
    str = str.gsub(/[^a-z0-9\s_]/, "") # nur a-z, 0-9, Leerzeichen, _
    str = str.strip.gsub(/\s+/, "_")
    str.empty? ? :spalte : str.to_sym
  end
end
