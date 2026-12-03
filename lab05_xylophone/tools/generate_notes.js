// Tạo lại bảy nốt PCM WAV bằng Node.js, không cần cài thư viện.
const fs = require('node:fs');
const path = require('node:path');

const sampleRate = 44100;
const duration = 0.68;
const pitches = [261.63, 293.66, 329.63, 349.23, 392, 440, 493.88];
// Bội tần cao tắt nhanh để mô phỏng tiếng thanh gỗ bị gõ.
const modes = [
  {ratio: 1, gain: 1, decay: 0.138},
  {ratio: 3.01, gain: 0.39, decay: 0.047},
  {ratio: 4.07, gain: 0.23, decay: 0.024},
  {ratio: 6.24, gain: 0.12, decay: 0.013},
  {ratio: 8.53, gain: 0.05, decay: 0.007},
];

const count = Math.round(sampleRate * duration);
const folder = path.resolve(__dirname, '..', 'assets');
fs.mkdirSync(folder, {recursive: true});

for (const [index, pitch] of pitches.entries()) {
  const samples = new Float64Array(count);
  let peak = 0;
  for (let i = 0; i < count; i++) {
    const time = i / sampleRate;
    const attack = 1 - Math.exp(-time / 0.0017);
    const tail = Math.min(1, (count - i - 1) / (sampleRate * 0.075));
    let sum = 0;
    for (const {ratio, gain, decay} of modes) {
      sum += gain * Math.exp(-time / decay) * Math.sin(2 * Math.PI * pitch * ratio * time);
    }
    const value = sum * attack * tail;
    samples[i] = value;
    peak = Math.max(peak, Math.abs(value));
  }

  const bytes = Buffer.alloc(44 + 2 * count);
  bytes.write('RIFF', 0);
  bytes.writeUInt32LE(bytes.length - 8, 4);
  bytes.write('WAVEfmt ', 8);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20);
  bytes.writeUInt16LE(1, 22);
  bytes.writeUInt32LE(sampleRate, 24);
  bytes.writeUInt32LE(sampleRate * 2, 28);
  bytes.writeUInt16LE(2, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write('data', 36);
  bytes.writeUInt32LE(count * 2, 40);
  for (let i = 0; i < count; i++) {
    bytes.writeInt16LE(Math.round(samples[i] * 21800 / peak), 44 + i * 2);
  }
  fs.writeFileSync(path.join(folder, `note${index + 1}.wav`), bytes);
}
