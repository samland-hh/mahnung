// script.js - JavaScript für Excel Datenübersicht Interaktivität

document.addEventListener('DOMContentLoaded', function() {
  console.log('Excel Datenübersicht geladen');
  
  const table = document.getElementById('data-table');
  const detailsContent = document.getElementById('details-content');
  const instruction = document.querySelector('.instruction');
  const showAllBtn = document.getElementById('show-all');
  const showDueBtn = document.getElementById('show-due');

  if (!table) {
    console.warn('Tabelle nicht gefunden');
    return;
  }

  // Filter Toggle Funktionalität
  if (showAllBtn && showDueBtn) {
    showAllBtn.addEventListener('click', () => toggleFilter('all'));
    showDueBtn.addEventListener('click', () => toggleFilter('due'));
  }

  function toggleFilter(mode) {
    const allRows = document.querySelectorAll('tr.data-row');
    
    // Button-Status aktualisieren
    showAllBtn.classList.toggle('active', mode === 'all');
    showDueBtn.classList.toggle('active', mode === 'due');
    
    // Zeilen ein-/ausblenden
    allRows.forEach(row => {
      const isDue = row.getAttribute('data-is-due') === 'true';
      
      if (mode === 'all') {
        row.classList.remove('hide-not-due');
        row.style.display = '';
      } else { // mode === 'due'
        if (isDue) {
          row.classList.remove('hide-not-due');
          row.style.display = '';
        } else {
          row.classList.add('hide-not-due');
          row.style.display = 'none';
        }
      }
    });
    
    // Zeilennummerierung aktualisieren
    updateRowNumbers();
    
    // Auswahl zurücksetzen wenn ausgewählte Zeile ausgeblendet wird
    const selectedRow = document.querySelector('tr.selected');
    if (selectedRow && selectedRow.style.display === 'none') {
      clearSelection();
    }
    
    // Anzahl aktualisieren
    updateRecordCount();
  }

  function updateRowNumbers() {
    const visibleRows = document.querySelectorAll('tr.data-row:not([style*="display: none"])');
    visibleRows.forEach((row, index) => {
      const numberCell = row.querySelector('.row-number');
      if (numberCell) {
        numberCell.textContent = index + 1;
      }
    });
  }

  function updateRecordCount() {
    const visibleRows = document.querySelectorAll('tr.data-row:not([style*="display: none"])').length;
    const recordCountElement = document.querySelector('.record-count');
    if (recordCountElement) {
      const mode = showDueBtn.classList.contains('active') ? 'fällige' : '';
      recordCountElement.textContent = `Anzahl ${mode} Datensätze: ${visibleRows}`;
    }
  }

  function clearSelection() {
    document.querySelectorAll('tr.selected').forEach(r => {
      r.classList.remove('selected');
      r.setAttribute('aria-selected', 'false');
    });
    
    if (detailsContent) {
      detailsContent.classList.add('hidden');
    }
    
    if (instruction) {
      instruction.style.display = 'block';
    }
  }

  if (!table) {
    console.warn('Tabelle nicht gefunden');
    return;
  }

  // Event-Handler für Tabellenzeilen
  table.addEventListener('click', function(e) {
    const row = e.target.closest('tr.data-row');
    if (!row) return;

    handleRowClick(row);
  });

  // Keyboard Navigation Support
  table.addEventListener('keydown', function(e) {
    if (e.key === 'Enter' || e.key === ' ') {
      const row = e.target.closest('tr.data-row');
      if (row) {
        e.preventDefault();
        handleRowClick(row);
      }
    }
  });

  function handleRowClick(row) {
    try {
      // Vorherige Auswahl entfernen
      document.querySelectorAll('tr.selected').forEach(r => {
        r.classList.remove('selected');
        r.setAttribute('aria-selected', 'false');
      });
      
      // Neue Auswahl markieren
      row.classList.add('selected');
      row.setAttribute('aria-selected', 'true');

      // Daten aus dem data-Attribut extrahieren
      const rowData = JSON.parse(row.getAttribute('data-row-data'));
      const rowIndex = row.getAttribute('data-row-index');
      
      displayDetails(rowData, rowIndex);
      
      // Accessibility: Focus auf Details setzen
      detailsContent.setAttribute('tabindex', '-1');
      detailsContent.focus();
      
    } catch (error) {
      console.error('Fehler beim Verarbeiten der Zeilendaten:', error);
      showError('Fehler beim Laden der Details');
    }
  }

  function displayDetails(rowData, rowIndex) {
    const detailsHtml = createDetailsHtml(rowData, rowIndex);
    
    detailsContent.innerHTML = detailsHtml;
    detailsContent.classList.remove('hidden');
    
    if (instruction) {
      instruction.style.display = 'none';
    }

    // Sanft zum Footer scrollen mit besserer Animation
    setTimeout(() => {
      detailsContent.scrollIntoView({ 
        behavior: 'smooth', 
        block: 'nearest' 
      });
    }, 100);
  }

  function createDetailsHtml(rowData, rowIndex) {
    const entries = Object.entries(rowData);
    const displayIndex = parseInt(rowIndex) + 1;

    if (entries.length === 0) {
      return `
        <h3>Details für Datensatz ${displayIndex}</h3>
        <p class="empty-value">Keine Details verfügbar</p>
      `;
    }

    return `
      <h3>Details für Datensatz ${displayIndex}</h3>
      <div class="detail-grid">
        ${entries.map(([key, value]) => {
          const displayKey = formatHeaderName(key);
          const displayValue = formatValue(value);
          return createDetailItem(displayKey, displayValue);
        }).join('')}
      </div>
    `;
  }

  function createDetailItem(label, value) {
    // Spezielle Behandlung für Belegnummer - klickbar für Copy-to-Clipboard
    if (label.toLowerCase().includes('belegnummer') || label.toLowerCase().includes('beleg nummer')) {
      return `
        <div class="detail-item">
          <div class="detail-label">${escapeHtml(label)}</div>
          <div class="detail-value">
            <span class="belegnr-clickable" onclick="copyToClipboard('${escapeHtml(value)}')" title="Klicken zum Kopieren">
              ${escapeHtml(value)}
            </span>
          </div>
        </div>
      `;
    }
    
    return `
      <div class="detail-item">
        <div class="detail-label">${escapeHtml(label)}</div>
        <div class="detail-value">${value}</div>
      </div>
    `;
  }

  function formatHeaderName(key) {
    if (!key) return 'Unbekannt';
    
    return key.toString()
      .replace(/_/g, ' ')
      .replace(/\b\w/g, letter => letter.toUpperCase())
      .trim();
  }

  function formatValue(value) {
    // Null, undefined oder leere Werte
    if (value === null || value === undefined || value === '') {
      return '<span class="empty-value">(leer)</span>';
    }
    
    // Zahlen formatieren
    if (typeof value === 'number') {
      if (Number.isInteger(value)) {
        return value.toLocaleString('de-DE');
      } else {
        return value.toLocaleString('de-DE', { 
          minimumFractionDigits: 2, 
          maximumFractionDigits: 2 
        });
      }
    }
    
    // Datum erkennen und formatieren
    if (typeof value === 'string' && isDateString(value)) {
      const date = new Date(value);
      if (!isNaN(date.getTime())) {
        return date.toLocaleDateString('de-DE', {
          year: 'numeric',
          month: '2-digit',
          day: '2-digit'
        });
      }
    }
    
    // Boolean Werte
    if (typeof value === 'boolean') {
      return value ? 'Ja' : 'Nein';
    }
    
    // URLs als Links darstellen
    if (typeof value === 'string' && isUrl(value)) {
      return `<a href="${escapeHtml(value)}" target="_blank" rel="noopener noreferrer">${escapeHtml(value)}</a>`;
    }
    
    // E-Mail Adressen als Links darstellen
    if (typeof value === 'string' && isEmail(value)) {
      return `<a href="mailto:${escapeHtml(value)}">${escapeHtml(value)}</a>`;
    }
    
    // Lange Texte kürzen mit Expand-Option
    const stringValue = value.toString();
    if (stringValue.length > 200) {
      return createExpandableText(stringValue);
    }
    
    return escapeHtml(stringValue);
  }

  function createExpandableText(text) {
    const shortText = text.substring(0, 200);
    const remainingText = text.substring(200);
    const id = 'expand_' + Math.random().toString(36).substr(2, 9);
    
    return `
      <span>${escapeHtml(shortText)}</span>
      <span id="${id}_more" style="display: none;">${escapeHtml(remainingText)}</span>
      <br>
      <button onclick="toggleText('${id}')" id="${id}_btn" class="expand-btn">
        Mehr anzeigen...
      </button>
    `;
  }

  // Helper Functions
  function isDateString(str) {
    const dateRegex = /^\d{4}-\d{2}-\d{2}|\d{2}[.\/]\d{2}[.\/]\d{4}|\d{4}[.\/]\d{2}[.\/]\d{2}/;
    return dateRegex.test(str);
  }

  function isUrl(str) {
    try {
      new URL(str);
      return str.startsWith('http://') || str.startsWith('https://');
    } catch {
      return false;
    }
  }

  function isEmail(str) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(str);
  }

  function escapeHtml(text) {
    if (typeof text !== 'string') return '';
    
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  function showError(message) {
    if (detailsContent) {
      detailsContent.innerHTML = `
        <h3>Fehler</h3>
        <div class="detail-item" style="border-color: #dc3545;">
          <div class="detail-value" style="color: #dc3545;">
            ${escapeHtml(message)}
          </div>
        </div>
      `;
      detailsContent.classList.remove('hidden');
      
      if (instruction) {
        instruction.style.display = 'none';
      }
    }
  }

  // Accessibility: Tabellenfokus für Keyboard Navigation
  const dataRows = document.querySelectorAll('tr.data-row');
  dataRows.forEach(row => {
    row.setAttribute('tabindex', '0');
    row.setAttribute('role', 'button');
    row.setAttribute('aria-label', 'Zeile anklicken für Details');
  });

  // Export-Funktionalität (optional)
  window.exportDetails = function() {
    const selectedRow = document.querySelector('tr.selected');
    if (!selectedRow) {
      alert('Bitte wählen Sie zuerst eine Zeile aus.');
      return;
    }

    try {
      const rowData = JSON.parse(selectedRow.getAttribute('data-row-data'));
      const text = Object.entries(rowData)
        .map(([key, value]) => `${formatHeaderName(key)}: ${value || '(leer)'}`)
        .join('\n');
      
      navigator.clipboard.writeText(text).then(() => {
        alert('Details in Zwischenablage kopiert!');
      }).catch(() => {
        // Fallback für ältere Browser
        const textarea = document.createElement('textarea');
        textarea.value = text;
        document.body.appendChild(textarea);
        textarea.select();
        document.execCommand('copy');
        document.body.removeChild(textarea);
        alert('Details in Zwischenablage kopiert!');
      });
    } catch (error) {
      console.error('Fehler beim Exportieren:', error);
      alert('Fehler beim Exportieren der Details.');
    }
  };
});

// Globale Funktion für Copy-to-Clipboard
function copyToClipboard(text) {
  navigator.clipboard.writeText(text).then(() => {
    // Visuelles Feedback
    showCopyFeedback(text);
  }).catch(() => {
    // Fallback für ältere Browser
    const textarea = document.createElement('textarea');
    textarea.value = text;
    document.body.appendChild(textarea);
    textarea.select();
    document.execCommand('copy');
    document.body.removeChild(textarea);
    showCopyFeedback(text);
  });
}

// Zeigt kurzes visuelles Feedback beim Kopieren
function showCopyFeedback(copiedText = '') {
  const feedback = document.createElement('div');
  feedback.textContent = `"${copiedText}" kopiert!`;
  feedback.style.cssText = `
    position: fixed;
    top: 20px;
    right: 20px;
    background: #2171b5;
    color: white;
    padding: 8px 16px;
    border-radius: 6px;
    font-size: 14px;
    font-weight: 500;
    z-index: 1000;
    animation: fadeInOut 2.5s ease-in-out;
    box-shadow: 0 4px 12px rgba(33, 113, 181, 0.3);
  `;
  
  document.body.appendChild(feedback);
  
  setTimeout(() => {
    if (document.body.contains(feedback)) {
      document.body.removeChild(feedback);
    }
  }, 2500);
}

// Globale Funktion für Expand/Collapse Text
function toggleText(id) {
  const moreText = document.getElementById(id + '_more');
  const button = document.getElementById(id + '_btn');
  
  if (moreText && button) {
    if (moreText.style.display === 'none') {
      moreText.style.display = 'inline';
      button.textContent = 'Weniger anzeigen...';
    } else {
      moreText.style.display = 'none';
      button.textContent = 'Mehr anzeigen...';
    }
  }
}