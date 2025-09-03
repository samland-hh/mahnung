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
