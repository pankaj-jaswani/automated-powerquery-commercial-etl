/**
 * Automated Cloud Commercial Operations Tracker (Google Apps Script)
 * Validates daily distributor submissions and refreshes executive KPI summary.
 */
function runDailyCommercialReconciliation() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const rawSheet = ss.getSheetByName('Staging_Feed');
  const auditSheet = ss.getSheetByName('Audit_Log');
  if (!rawSheet || !auditSheet) {
    throw new Error('Required sheets Staging_Feed or Audit_Log missing.');
  }

  const rows = rawSheet.getDataRange().getValues();
  const header = rows[0];
  const data = rows.slice(1).filter(r => r[0] !== '');

  let totalGross = 0;
  let totalNet = 0;
  let exceptionCount = 0;

  for (const row of data) {
    const gross = Number(row[4] || 0);
    const disc = Number(row[5] || 0);
    const net = gross - disc;
    totalGross += gross;
    totalNet += net;
    if (gross > 0 && disc / gross > 0.22) {
      exceptionCount += 1;
    }
  }

  auditSheet.appendRow([
    new Date(),
    data.length,
    Number(totalGross.toFixed(2)),
    Number(totalNet.toFixed(2)),
    exceptionCount,
    exceptionCount === 0 ? 'VERIFIED' : 'REVIEW_REQUIRED'
  ]);
}