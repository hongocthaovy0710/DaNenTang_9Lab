// Tạo nền sao 1080 × 1920 bằng các module Node.js có sẵn.
const fs = require('node:fs');
const path = require('node:path');
const { deflateSync } = require('node:zlib');

const width = 1080;
const height = 1920;
const stride = width * 3 + 1;
const pixels = Buffer.alloc(stride * height);
let seed = 72046;
function random() {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return seed / 4294967296;
}

for (let y = 0; y < height; y++) {
  const v = y / height;
  for (let x = 0; x < width; x++) {
    const u = x / width;
    const glow = Math.exp(-(((u - 0.56) / 0.51) ** 2 + ((v - 0.66) / 0.34) ** 2));
    const haze = Math.exp(-(((u - 0.19) / 0.57) ** 2 + ((v - 0.34) / 0.57) ** 2));
    const vignette = 1 - 0.22 * ((u - 0.5) * 2) ** 2;
    const grain = random() - 0.5;
    const offset = y * stride + x * 3 + 1;
    pixels[offset] = Math.round((3 + 3 * glow + 3 * haze) * vignette + grain);
    pixels[offset + 1] = Math.round((13 + 65 * glow + 22 * haze) * vignette + grain);
    pixels[offset + 2] = Math.round((34 + 78 * glow + 36 * haze) * vignette + grain);
  }
}

for (let i = 0; i < 1400; i++) {
  const centerX = Math.floor(random() * width);
  const centerY = Math.floor(random() * height);
  const size = 0.45 + random() ** 3 * 2;
  const intensity = 20 + random() ** 3 * 137;
  const radius = Math.ceil(size * 2);
  for (let y = Math.max(0, centerY - radius); y < Math.min(height, centerY + radius + 1); y++) {
    for (let x = Math.max(0, centerX - radius); x < Math.min(width, centerX + radius + 1); x++) {
      const dx = x - centerX;
      const dy = y - centerY;
      const light = Math.exp(-(dx * dx + dy * dy) / (size * size)) * intensity;
      const offset = y * stride + x * 3 + 1;
      for (const [channel, weight] of [0.59, 0.81, 1].entries()) {
        pixels[offset + channel] = Math.min(255, Math.round(pixels[offset + channel] + weight * light));
      }
    }
  }
}

function chunk(type, data) {
  const payload = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  let crc = 0xffffffff;
  for (const byte of payload) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) {
      crc = (crc >>> 1) ^ ((crc & 1) ? 0xedb88320 : 0);
    }
  }
  const result = Buffer.alloc(payload.length + 8);
  result.writeUInt32BE(data.length, 0);
  payload.copy(result, 4);
  result.writeUInt32BE((crc ^ 0xffffffff) >>> 0, result.length - 4);
  return result;
}

const header = Buffer.alloc(13);
header.writeUInt32BE(width, 0);
header.writeUInt32BE(height, 4);
header[8] = 8;
header[9] = 2;
const folder = path.join(__dirname, '..', 'images');
fs.mkdirSync(folder, { recursive: true });
fs.writeFileSync(path.join(folder, 'background.png'), Buffer.concat([
  Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
  chunk('IHDR', header),
  chunk('IDAT', deflateSync(pixels, { level: 8 })),
  chunk('IEND', Buffer.alloc(0)),
]));
