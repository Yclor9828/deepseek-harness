import { readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(join(here, '..', 'package.json'))
const sharp = require('sharp')

const svgPath = join(here, 'dsh-custom.svg')
const icoPath = join(here, 'dsh-custom.ico')
const sizes = [16, 24, 32, 48, 64, 128, 256]

const svg = readFileSync(svgPath)
const entries = await Promise.all(
  sizes.map(async (size) => ({
    size,
    png: await sharp(svg, { density: Math.max(72, Math.round((72 * size) / 512 * 2)) })
      .resize(size, size)
      .png()
      .toBuffer(),
  })),
)

const header = Buffer.alloc(6 + 16 * entries.length)
header.writeUInt16LE(0, 0)
header.writeUInt16LE(1, 2)
header.writeUInt16LE(entries.length, 4)

let offset = header.length
entries.forEach((entry, index) => {
  const at = 6 + 16 * index
  header.writeUInt8(entry.size % 256, at)
  header.writeUInt8(entry.size % 256, at + 1)
  header.writeUInt8(0, at + 2)
  header.writeUInt8(0, at + 3)
  header.writeUInt16LE(1, at + 4)
  header.writeUInt16LE(32, at + 6)
  header.writeUInt32LE(entry.png.length, at + 8)
  header.writeUInt32LE(offset, at + 12)
  offset += entry.png.length
})

writeFileSync(icoPath, Buffer.concat([header, ...entries.map((entry) => entry.png)]))
console.log(`Wrote ${icoPath} (${sizes.join(', ')} px)`)
