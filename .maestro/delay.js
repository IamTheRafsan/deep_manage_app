// Helper: busy-wait delay for Maestro flows
// Set DELAY_MS via evalScript before calling:
//   - evalScript: ${output.DELAY_MS = '2000'}
//   - runScript: delay.js

var ms = Number(DELAY_MS || 1500);
var start = Date.now();
while (Date.now() - start < ms) {
  // busy wait
}
