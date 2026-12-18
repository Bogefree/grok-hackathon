// Mira, drawn with the same ASCII frames and colors as the desktop dancer.
// The body idles. The face is driven by the voice call.

export const COLUMNS = 25;
export const ROWS = 16;

const IDLE = [
  "                         ",
  "                         ",
  "                         ",
  "         ###             ",
  "      .'#####'.          ",
  "    /         \\          ",
  "   (  o   o  )~~         ",
  "    |    v    |          ",
  "     \\  \\_/  /           ",
  "        _|:::|_          ",
  "       / |:::| \\         ",
  "        |:::|            ",
  "       /|   |\\           ",
  "      / |   | \\          ",
  "     '  |   |  '         ",
  "         =   =           ",
];

const BOP = [
  "                         ",
  "                         ",
  "                         ",
  "         ###             ",
  "      .'#####'.          ",
  "    /         \\          ",
  "   (  o   o  )~~~        ",
  "    |    v    |          ",
  "     \\  \\_/  /           ",
  "         _|:::|_         ",
  "        / |:::| \\        ",
  "         |:::|           ",
  "        /|   |\\          ",
  "       / |   | \\         ",
  "      '  |   |  '        ",
  "          =   =          ",
];

const EYE = new Set(["o", "O", "^", "-", "x", "~", "."]);

export function setEyes(line, left, right) {
  return line.replace(/\(([^)]*)\)/, (_, inner) => {
    const chars = [...inner];
    let placed = 0;
    for (let i = 0; i < chars.length && placed < 2; i++) {
      if (EYE.has(chars[i])) {
        chars[i] = placed === 0 ? left : right;
        placed++;
      }
    }
    return `(${chars.join("")})`;
  });
}

export function setNose(line, nose) {
  return line.replace(/[vw]/, nose);
}

export function setMouth(line, mouth) {
  if (line.includes("\\_/")) return line.replace("\\_/", mouth);
  return line;
}

export function compose(bodyName, face) {
  const body = (bodyName === "bop" ? BOP : IDLE).slice();
  body[6] = setEyes(body[6], face.left, face.right);
  body[7] = setNose(body[7], face.nose);
  body[8] = setMouth(body[8], face.mouth);
  return body;
}

// Three characters, so the jaw stays where the dancer drew it.
export function mouthShape(level, flap) {
  if (level < 0.018) return "\\_/";
  const shapes = [" . ", " - ", " u ", " o ", " O ", "===", "\\O/"];
  const energy = Math.min(1, (level - 0.018) / 0.16);
  let index = Math.round(energy * (shapes.length - 2));
  if (flap > 0.55 && index > 0) index -= 1;
  if (flap < 0.2 && index < shapes.length - 1) index += 1;
  return shapes[Math.max(0, Math.min(shapes.length - 1, index))];
}

export function expressionFor({ agentState, mood, speaking, userTalking, blink }) {
  if (blink && !speaking) {
    return { left: "-", right: "-", nose: "v", mouth: "\\_/" };
  }
  if (speaking) {
    const base = {
      question: { left: "O", right: "o", nose: "v" },
      pleased: { left: "^", right: "^", nose: "v" },
      concerned: { left: "o", right: "o", nose: "w" },
      listen: { left: "^", right: "^", nose: "v" },
    }[mood] ?? { left: "o", right: "o", nose: "v" };
    return { ...base, mouth: " o " };
  }
  if (agentState === "thinking") {
    return { left: "-", right: "o", nose: "w", mouth: " - " };
  }
  if (userTalking || agentState === "listening") {
    return { left: "^", right: "^", nose: "v", mouth: " . " };
  }
  if (mood === "pleased") {
    return { left: "^", right: "^", nose: "v", mouth: " u " };
  }
  if (mood === "concerned") {
    return { left: "o", right: "o", nose: "w", mouth: " n " };
  }
  if (mood === "question") {
    return { left: "O", right: "o", nose: "v", mouth: " o " };
  }
  return { left: "o", right: "o", nose: "v", mouth: "\\_/" };
}

export function moodFromText(text) {
  const line = text.toLowerCase();
  if (line.includes("?")) return "question";
  if (/\b(haha|love|nice|glad|great|fun)\b/.test(line)) return "pleased";
  if (/\b(sorry|oh no|worried)\b/.test(line)) return "concerned";
  return "neutral";
}

const COLORS = {
  "#": "#ff477c",
  "~": "#ff9ecc",
  ":": "#9e6bff",
  o: "#dbfaff",
  O: "#dbfaff",
  "^": "#dbfaff",
  "-": "#dbfaff",
  x: "#ff8fb0",
  ".": "#ff8fb0",
  v: "#ff598c",
  w: "#ff598c",
  u: "#ff598c",
  "=": "#ffbcdc",
  "*": "#ffe05a",
  "+": "#ffe05a",
};

function colorFor(ch) {
  return COLORS[ch] ?? "#fff5e8";
}

export function drawMira(ctx, rows, width, height, { sparkle = 0 } = {}) {
  ctx.clearRect(0, 0, width, height);
  const fontSize = Math.min(width / 16.5, height / 18.2);
  ctx.font = `700 ${fontSize}px Menlo, ui-monospace, monospace`;
  ctx.textBaseline = "top";
  const charWidth = ctx.measureText("M").width;
  const lineHeight = fontSize * 0.94;
  const blockWidth = charWidth * COLUMNS;
  const blockHeight = lineHeight * ROWS;
  const originX = (width - blockWidth) / 2;
  const originY = (height - blockHeight) / 2 + fontSize * 0.2;

  ctx.fillStyle = "rgba(0,0,0,0.28)";
  ctx.beginPath();
  ctx.ellipse(
    width / 2,
    originY + blockHeight - lineHeight * 0.35,
    blockWidth * 0.22,
    Math.max(6, fontSize * 0.18),
    0,
    0,
    Math.PI * 2,
  );
  ctx.fill();

  const outline = Math.max(1, fontSize / 16);
  const offsets = [
    [-outline, 0], [outline, 0], [0, -outline], [0, outline],
    [-outline, -outline], [outline, -outline], [-outline, outline], [outline, outline],
  ];

  for (let row = 0; row < rows.length; row++) {
    const line = rows[row];
    for (let col = 0; col < line.length; col++) {
      const ch = line[col];
      if (ch === " ") continue;
      const x = originX + col * charWidth;
      const y = originY + row * lineHeight;
      ctx.fillStyle = "rgba(0,0,0,0.92)";
      for (const [dx, dy] of offsets) ctx.fillText(ch, x + dx, y + dy);
      ctx.fillStyle = colorFor(ch);
      ctx.fillText(ch, x, y);
    }
  }

  if (sparkle > 0.2) {
    ctx.font = `700 ${fontSize}px Menlo, ui-monospace, monospace`;
    const marks = ["+", "*", "+"];
    for (let i = 0; i < 4; i++) {
      const angle = sparkle * (1.3 + i * 0.2) + i;
      const x = width / 2 + Math.cos(angle) * blockWidth * 0.42;
      const y = originY + blockHeight * 0.28 + Math.sin(angle * 1.2) * blockHeight * 0.16;
      const ch = marks[i % marks.length];
      ctx.fillStyle = "rgba(0,0,0,0.9)";
      for (const [dx, dy] of offsets) ctx.fillText(ch, x + dx, y + dy);
      ctx.fillStyle = colorFor(ch);
      ctx.fillText(ch, x, y);
    }
  }
}

export function createAnalyser(audioContext, mediaStreamTrack) {
  const stream = new MediaStream([mediaStreamTrack]);
  const source = audioContext.createMediaStreamSource(stream);
  const analyser = audioContext.createAnalyser();
  analyser.fftSize = 1024;
  analyser.smoothingTimeConstant = 0.45;
  source.connect(analyser);
  const samples = new Uint8Array(analyser.fftSize);
  return {
    level() {
      analyser.getByteTimeDomainData(samples);
      let sum = 0;
      for (let i = 0; i < samples.length; i++) {
        const v = (samples[i] - 128) / 128;
        sum += v * v;
      }
      return Math.sqrt(sum / samples.length);
    },
    close() {
      source.disconnect();
    },
  };
}
