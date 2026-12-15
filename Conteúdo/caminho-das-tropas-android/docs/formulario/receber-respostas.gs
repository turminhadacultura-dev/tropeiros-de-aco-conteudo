// Recebe as respostas do formulário de teste do Tropeiros de Aço e grava na planilha.
// Cole este código em: planilha > Extensões > Apps Script, e implante como "App da Web".
// Cada colega vira uma linha; se ele enviar de novo, a linha dele é atualizada.

const ABA = 'Respostas';

function doPost(e) {
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);
  try {
    const d = JSON.parse(e.postData.contents); // {id, campos: [[cabeçalho, valor], ...]}
    const ss = SpreadsheetApp.getActiveSpreadsheet();
    const sh = ss.getSheetByName(ABA) || ss.insertSheet(ABA);
    let cab = sh.getLastColumn() ? sh.getRange(1, 1, 1, sh.getLastColumn()).getValues()[0] : [];
    if (!cab.length) {
      cab = ['id', 'Enviado em'];
      sh.getRange(1, 1, 1, 2).setValues([cab]).setFontWeight('bold');
      sh.setFrozenRows(1);
    }
    d.campos.forEach(([h]) => {
      if (!cab.includes(h)) {
        cab.push(h);
        sh.getRange(1, cab.length).setValue(h).setFontWeight('bold');
      }
    });
    const limpa = v => (typeof v === 'string' && /^[=+\-@]/.test(v) ? "'" + v : v);
    const linha = cab.map(h => (h === 'id' ? String(d.id) : h === 'Enviado em' ? new Date() : ''));
    d.campos.forEach(([h, v]) => { linha[cab.indexOf(h)] = limpa(v); });
    const n = sh.getLastRow();
    const ids = n > 1 ? sh.getRange(2, 1, n - 1, 1).getValues().map(r => String(r[0])) : [];
    const i = ids.indexOf(String(d.id));
    sh.getRange(i >= 0 ? i + 2 : n + 1, 1, 1, linha.length).setValues([linha]);
    return ContentService.createTextOutput('ok');
  } finally {
    lock.releaseLock();
  }
}

function doGet() {
  return ContentService.createTextOutput('Formulário do Tropeiros de Aço: recebendo respostas.');
}
