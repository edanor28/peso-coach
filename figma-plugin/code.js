// Plugin oficial de Figma para PesoCoach iOS
// Dibuja las 5 vistas nativas de iPhone 15/16 Pro con estilo Glassmorphism

async function main() {
  // Cargar tipografías base
  await figma.loadFontAsync({ family: "Inter", style: "Regular" });
  await figma.loadFontAsync({ family: "Inter", style: "Medium" });
  await figma.loadFontAsync({ family: "Inter", style: "SemiBold" });
  await figma.loadFontAsync({ family: "Inter", style: "Bold" });

  const colors = {
    bgDark: { r: 0.04, g: 0.05, b: 0.09 },
    glassBg: { r: 0.12, g: 0.16, b: 0.24 },
    glassBorder: { r: 1, g: 1, b: 1 },
    accentGreen: { r: 0.063, g: 0.725, b: 0.506 },
    accentIndigo: { r: 0.388, g: 0.4, b: 0.945 },
    textWhite: { r: 1, g: 1, b: 1 },
    textMuted: { r: 0.58, g: 0.64, b: 0.72 },
    dangerRed: { r: 0.937, g: 0.267, b: 0.267 }
  };

  const screenWidth = 393;
  const screenHeight = 852;
  const gap = 80;
  const createdFrames = [];

  function createScreen(title, index) {
    const frame = figma.createFrame();
    frame.name = `iPhone 16 Pro - ${title}`;
    frame.resize(screenWidth, screenHeight);
    frame.x = index * (screenWidth + gap);
    frame.y = 0;
    frame.cornerRadius = 52;
    frame.clipsContent = true;
    frame.fills = [{ type: "SOLID", color: colors.bgDark }];

    // Dynamic Island
    const island = figma.createFrame();
    island.name = "Dynamic Island";
    island.resize(126, 36);
    island.x = (screenWidth - 126) / 2;
    island.y = 12;
    island.cornerRadius = 18;
    island.fills = [{ type: "SOLID", color: { r: 0, g: 0, b: 0 } }];
    frame.appendChild(island);

    // Status Bar hora
    const time = figma.createText();
    time.characters = "9:41";
    time.fontSize = 15;
    time.fontName = { family: "Inter", style: "SemiBold" };
    time.fills = [{ type: "SOLID", color: colors.textWhite }];
    time.x = 36;
    time.y = 18;
    frame.appendChild(time);

    return frame;
  }

  function createGlassCard(parent, x, y, width, height, cornerRadius = 22) {
    const card = figma.createFrame();
    card.name = "GlassCard";
    card.x = x;
    card.y = y;
    card.resize(width, height);
    card.cornerRadius = cornerRadius;
    card.fills = [{ type: "SOLID", color: colors.glassBg, opacity: 0.55 }];
    card.strokes = [{ type: "SOLID", color: colors.glassBorder, opacity: 0.15 }];
    card.strokeWeight = 1;
    card.effects = [
      { type: "BACKGROUND_BLUR", radius: 24, visible: true },
      { type: "DROP_SHADOW", color: { r: 0, g: 0, b: 0, a: 0.35 }, offset: { x: 0, y: 8 }, radius: 14, visible: true }
    ];
    parent.appendChild(card);
    return card;
  }

  function createButton(parent, text, x, y, width = 353, height = 54, bgColor = colors.accentGreen) {
    const btn = figma.createFrame();
    btn.name = "PrimaryButton";
    btn.x = x;
    btn.y = y;
    btn.resize(width, height);
    btn.cornerRadius = 16;
    btn.fills = [{ type: "SOLID", color: bgColor }];
    
    const label = figma.createText();
    label.characters = text;
    label.fontSize = 16;
    label.fontName = { family: "Inter", style: "Bold" };
    label.fills = [{ type: "SOLID", color: colors.textWhite }];
    btn.appendChild(label);
    label.x = (width - label.width) / 2;
    label.y = (height - label.height) / 2;
    
    parent.appendChild(btn);
    return btn;
  }

  function createTabBar(parent, activeIndex) {
    const bar = createGlassCard(parent, 20, 754, 353, 68, 34);
    bar.name = "FloatingTabBar";
    const items = [
      { name: "Hoy", icon: "⚡" },
      { name: "Plan", icon: "📅" },
      { name: "Progreso", icon: "📈" },
      { name: "Perfil", icon: "👤" }
    ];
    items.forEach((item, i) => {
      const isActive = i === activeIndex;
      const t = figma.createText();
      t.characters = `${item.icon}\n${item.name}`;
      t.textAlignHorizontal = "CENTER";
      t.fontSize = 11;
      t.fontName = { family: "Inter", style: isActive ? "Bold" : "Medium" };
      t.fills = [{ type: "SOLID", color: isActive ? colors.accentGreen : colors.textMuted }];
      bar.appendChild(t);
      t.x = 24 + i * 82;
      t.y = 16;
    });
  }

  // ==========================================
  // PANTALLA 1: ONBOARDING
  // ==========================================
  const s1 = createScreen("Onboarding", 0);
  createdFrames.push(s1);

  const s1Step = figma.createText();
  s1Step.characters = "PASO 1 DE 3";
  s1Step.fontSize = 12;
  s1Step.fontName = { family: "Inter", style: "Bold" };
  s1Step.fills = [{ type: "SOLID", color: colors.accentGreen }];
  s1Step.x = 24;
  s1Step.y = 80;
  s1.appendChild(s1Step);

  const s1Title = figma.createText();
  s1Title.characters = "¿Cuál es tu\nobjetivo clave?";
  s1Title.fontSize = 32;
  s1Title.fontName = { family: "Inter", style: "Bold" };
  s1Title.fills = [{ type: "SOLID", color: colors.textWhite }];
  s1Title.x = 24;
  s1Title.y = 104;
  s1.appendChild(s1Title);

  const options = [
    { title: "Perder grasa corporal", desc: "Déficit calórico progresivo y circuitos de tonificación", selected: true },
    { title: "Ganar fuerza y masa magra", desc: "Entrenamientos estructurados de hipertrofia", selected: false },
    { title: "Salud y recomposición", desc: "Mantener energía y mejorar resistencia general", selected: false }
  ];

  options.forEach((opt, idx) => {
    const card = createGlassCard(s1, 20, 210 + idx * 105, 353, 90, 20);
    if (opt.selected) {
      card.strokes = [{ type: "SOLID", color: colors.accentGreen, opacity: 0.8 }];
      card.strokeWeight = 1.5;
    }
    const tTitle = figma.createText();
    tTitle.characters = opt.title;
    tTitle.fontSize = 16;
    tTitle.fontName = { family: "Inter", style: "SemiBold" };
    tTitle.fills = [{ type: "SOLID", color: colors.textWhite }];
    tTitle.x = 20;
    tTitle.y = 18;
    card.appendChild(tTitle);

    const tDesc = figma.createText();
    tDesc.characters = opt.desc;
    tDesc.fontSize = 12;
    tDesc.fontName = { family: "Inter", style: "Regular" };
    tDesc.fills = [{ type: "SOLID", color: colors.textMuted }];
    tDesc.x = 20;
    tDesc.y = 44;
    card.appendChild(tDesc);
  });

  createButton(s1, "Continuar con el Coach IA", 20, 750);

  // ==========================================
  // PANTALLA 2: HOY (DASHBOARD)
  // ==========================================
  const s2 = createScreen("Hoy", 1);
  createdFrames.push(s2);

  const s2Date = figma.createText();
  s2Date.characters = "MARTES, 14 OCTUBRE";
  s2Date.fontSize = 12;
  s2Date.fontName = { family: "Inter", style: "Bold" };
  s2Date.fills = [{ type: "SOLID", color: colors.textMuted }];
  s2Date.x = 24;
  s2Date.y = 75;
  s2.appendChild(s2Date);

  const s2Title = figma.createText();
  s2Title.characters = "Tu Entrenamiento";
  s2Title.fontSize = 28;
  s2Title.fontName = { family: "Inter", style: "Bold" };
  s2Title.fills = [{ type: "SOLID", color: colors.textWhite }];
  s2Title.x = 24;
  s2Title.y = 96;
  s2.appendChild(s2Title);

  // Tarjeta Hero IA
  const s2Hero = createGlassCard(s2, 20, 145, 353, 145, 24);
  s2Hero.fills = [{ type: "SOLID", color: colors.accentIndigo, opacity: 0.22 }];
  s2Hero.strokes = [{ type: "SOLID", color: colors.accentIndigo, opacity: 0.4 }];

  const s2Badge = figma.createText();
  s2Badge.characters = "PROPUESTA DE GEMINI IA";
  s2Badge.fontSize = 10;
  s2Badge.fontName = { family: "Inter", style: "Bold" };
  s2Badge.fills = [{ type: "SOLID", color: colors.accentGreen }];
  s2Badge.x = 18;
  s2Badge.y = 16;
  s2Hero.appendChild(s2Badge);

  const s2HeroTitle = figma.createText();
  s2HeroTitle.characters = "Fuerza Pierna + Quema Grasa";
  s2HeroTitle.fontSize = 18;
  s2HeroTitle.fontName = { family: "Inter", style: "Bold" };
  s2HeroTitle.fills = [{ type: "SOLID", color: colors.textWhite }];
  s2HeroTitle.x = 18;
  s2HeroTitle.y = 36;
  s2Hero.appendChild(s2HeroTitle);

  const s2HeroMeta = figma.createText();
  s2HeroMeta.characters = "4 Ejercicios · 35 min · 280 kcal est.";
  s2HeroMeta.fontSize = 13;
  s2HeroMeta.fontName = { family: "Inter", style: "Medium" };
  s2HeroMeta.fills = [{ type: "SOLID", color: colors.textMuted }];
  s2HeroMeta.x = 18;
  s2HeroMeta.y = 62;
  s2Hero.appendChild(s2HeroMeta);

  createButton(s2Hero, "Iniciar Sesión", 18, 92, 317, 40);

  // Lista de Ejercicios
  const exercises = [
    { name: "Sentadilla Goblet", sets: "3 series x 12 reps", done: true },
    { name: "Zancadas alternas", sets: "3 series x 10/pierna", done: false },
    { name: "Plancha Abdominal", sets: "3 series x 45 seg", done: false }
  ];

  exercises.forEach((ex, idx) => {
    const card = createGlassCard(s2, 20, 310 + idx * 80, 353, 68, 18);
    const check = figma.createFrame();
    check.resize(24, 24);
    check.cornerRadius = 8;
    check.x = 16;
    check.y = 22;
    check.fills = [{ type: "SOLID", color: ex.done ? colors.accentGreen : colors.glassBg }];
    check.strokes = [{ type: "SOLID", color: colors.glassBorder, opacity: 0.3 }];
    card.appendChild(check);

    const name = figma.createText();
    name.characters = ex.name;
    name.fontSize = 15;
    name.fontName = { family: "Inter", style: "SemiBold" };
    name.fills = [{ type: "SOLID", color: colors.textWhite }];
    name.x = 52;
    name.y = 15;
    card.appendChild(name);

    const reps = figma.createText();
    reps.characters = ex.sets;
    reps.fontSize = 12;
    reps.fontName = { family: "Inter", style: "Regular" };
    reps.fills = [{ type: "SOLID", color: colors.textMuted }];
    reps.x = 52;
    reps.y = 36;
    card.appendChild(reps);
  });

  createTabBar(s2, 0);

  // ==========================================
  // PANTALLA 3: PLAN SEMANAL
  // ==========================================
  const s3 = createScreen("Plan", 2);
  createdFrames.push(s3);

  const s3Title = figma.createText();
  s3Title.characters = "Plan Semanal";
  s3Title.fontSize = 28;
  s3Title.fontName = { family: "Inter", style: "Bold" };
  s3Title.fills = [{ type: "SOLID", color: colors.textWhite }];
  s3Title.x = 24;
  s3Title.y = 80;
  s3.appendChild(s3Title);

  const days = [
    { day: "LUN", status: "Completado", desc: "Tren Superior & Core", color: colors.accentGreen },
    { day: "MAR", status: "Hoy", desc: "Pierna & HIIT Cardio", color: colors.accentGreen },
    { day: "MIÉ", status: "Descanso Activo", desc: "Movilidad & Caminata", color: colors.textMuted },
    { day: "JUE", status: "Programado", desc: "Empuje & Hombro", color: colors.accentIndigo },
    { day: "VIE", status: "Programado", desc: "Full Body Burn", color: colors.accentIndigo }
  ];

  days.forEach((d, idx) => {
    const card = createGlassCard(s3, 20, 135 + idx * 82, 353, 72, 18);
    const dayBadge = figma.createText();
    dayBadge.characters = d.day;
    dayBadge.fontSize = 14;
    dayBadge.fontName = { family: "Inter", style: "Bold" };
    dayBadge.fills = [{ type: "SOLID", color: d.color }];
    dayBadge.x = 18;
    dayBadge.y = 18;
    card.appendChild(dayBadge);

    const dayDesc = figma.createText();
    dayDesc.characters = d.desc;
    dayDesc.fontSize = 15;
    dayDesc.fontName = { family: "Inter", style: "SemiBold" };
    dayDesc.fills = [{ type: "SOLID", color: colors.textWhite }];
    dayDesc.x = 75;
    dayDesc.y = 16;
    card.appendChild(dayDesc);

    const dayStatus = figma.createText();
    dayStatus.characters = d.status;
    dayStatus.fontSize = 12;
    dayStatus.fontName = { family: "Inter", style: "Medium" };
    dayStatus.fills = [{ type: "SOLID", color: colors.textMuted }];
    dayStatus.x = 75;
    dayStatus.y = 38;
    card.appendChild(dayStatus);
  });

  createButton(s3, "Regenerar Plan con IA", 20, 580, 353, 50, colors.accentIndigo);
  createTabBar(s3, 1);

  // ==========================================
  // PANTALLA 4: PROGRESO (SWIFT CHARTS)
  // ==========================================
  const s4 = createScreen("Progreso", 3);
  createdFrames.push(s4);

  const s4Title = figma.createText();
  s4Title.characters = "Evolución de Peso";
  s4Title.fontSize = 28;
  s4Title.fontName = { family: "Inter", style: "Bold" };
  s4Title.fills = [{ type: "SOLID", color: colors.textWhite }];
  s4Title.x = 24;
  s4Title.y = 80;
  s4.appendChild(s4Title);

  // Tarjeta de Métrica y Gráfica
  const chartCard = createGlassCard(s4, 20, 130, 353, 270, 24);
  const currentWeight = figma.createText();
  currentWeight.characters = "78.4 kg";
  currentWeight.fontSize = 36;
  currentWeight.fontName = { family: "Inter", style: "Bold" };
  currentWeight.fills = [{ type: "SOLID", color: colors.textWhite }];
  currentWeight.x = 20;
  currentWeight.y = 20;
  chartCard.appendChild(currentWeight);

  const delta = figma.createText();
  delta.characters = "▼ -2.1 kg este mes";
  delta.fontSize = 13;
  delta.fontName = { family: "Inter", style: "Bold" };
  delta.fills = [{ type: "SOLID", color: colors.accentGreen }];
  delta.x = 170;
  delta.y = 34;
  chartCard.appendChild(delta);

  // Representación vectorial del gráfico Swift Charts
  const chartMock = figma.createFrame();
  chartMock.resize(313, 130);
  chartMock.x = 20;
  chartMock.y = 80;
  chartMock.fills = [{ type: "SOLID", color: colors.bgDark, opacity: 0.4 }];
  chartMock.cornerRadius = 14;
  chartCard.appendChild(chartMock);

  const chartLine = figma.createVector();
  chartLine.vectorPaths = [{
    windingRule: "NONZERO",
    data: "M 10 90 C 70 85, 120 60, 180 50 C 230 42, 270 25, 300 20"
  }];
  chartLine.strokes = [{ type: "SOLID", color: colors.accentGreen }];
  chartLine.strokeWeight = 3;
  chartMock.appendChild(chartLine);

  const s4Ranges = figma.createText();
  s4Ranges.characters = "1S      1M      3M      6M      TODO";
  s4Ranges.fontSize = 11;
  s4Ranges.fontName = { family: "Inter", style: "SemiBold" };
  s4Ranges.fills = [{ type: "SOLID", color: colors.textMuted }];
  s4Ranges.x = 35;
  s4Ranges.y = 228;
  chartCard.appendChild(s4Ranges);

  createButton(s4, "+ Registrar Peso de Hoy", 20, 420, 353, 52);

  const histTitle = figma.createText();
  histTitle.characters = "HISTORIAL";
  histTitle.fontSize = 12;
  histTitle.fontName = { family: "Inter", style: "Bold" };
  histTitle.fills = [{ type: "SOLID", color: colors.textMuted }];
  histTitle.x = 24;
  histTitle.y = 495;
  s4.appendChild(histTitle);

  const histCard = createGlassCard(s4, 20, 520, 353, 100, 18);
  const h1 = figma.createText();
  h1.characters = "12 Oct · 78.4 kg\n10 Oct · 78.9 kg\n07 Oct · 79.3 kg";
  h1.fontSize = 14;
  h1.fontName = { family: "Inter", style: "Medium" };
  h1.fills = [{ type: "SOLID", color: colors.textWhite }];
  h1.lineHeight = { value: 24, unit: "PIXELS" };
  h1.x = 20;
  h1.y = 15;
  histCard.appendChild(h1);

  createTabBar(s4, 2);

  // ==========================================
  // PANTALLA 5: PERFIL & RGPD
  // ==========================================
  const s5 = createScreen("Perfil", 4);
  createdFrames.push(s5);

  const s5Title = figma.createText();
  s5Title.characters = "Perfil & Ajustes";
  s5Title.fontSize = 28;
  s5Title.fontName = { family: "Inter", style: "Bold" };
  s5Title.fills = [{ type: "SOLID", color: colors.textWhite }];
  s5Title.x = 24;
  s5Title.y = 80;
  s5.appendChild(s5Title);

  // Tarjeta Usuario
  const userCard = createGlassCard(s5, 20, 130, 353, 110, 22);
  const avatar = figma.createFrame();
  avatar.resize(60, 60);
  avatar.cornerRadius = 30;
  avatar.x = 18;
  avatar.y = 25;
  avatar.fills = [{ type: "SOLID", color: colors.accentIndigo }];
  userCard.appendChild(avatar);

  const userName = figma.createText();
  userName.characters = "Eduardo";
  userName.fontSize = 18;
  userName.fontName = { family: "Inter", style: "Bold" };
  userName.fills = [{ type: "SOLID", color: colors.textWhite }];
  userName.x = 92;
  userName.y = 30;
  userCard.appendChild(userName);

  const userStats = figma.createText();
  userStats.characters = "Meta: 73.0 kg · 1.78 m";
  userStats.fontSize = 13;
  userStats.fontName = { family: "Inter", style: "Medium" };
  userStats.fills = [{ type: "SOLID", color: colors.textMuted }];
  userStats.x = 92;
  userStats.y = 56;
  userCard.appendChild(userStats);

  // Opciones
  const profileOptions = [
    { title: "Días de entrenamiento semanales", val: "4 días" },
    { title: "Material disponible", val: "Mancuernas + Peso corporal" },
    { title: "Exportar mis datos (RGPD)", val: "JSON" }
  ];

  profileOptions.forEach((opt, idx) => {
    const card = createGlassCard(s5, 20, 260 + idx * 72, 353, 62, 16);
    const oTitle = figma.createText();
    oTitle.characters = opt.title;
    oTitle.fontSize = 14;
    oTitle.fontName = { family: "Inter", style: "Medium" };
    oTitle.fills = [{ type: "SOLID", color: colors.textWhite }];
    oTitle.x = 18;
    oTitle.y = 22;
    card.appendChild(oTitle);

    const oVal = figma.createText();
    oVal.characters = opt.val;
    oVal.fontSize = 13;
    oVal.fontName = { family: "Inter", style: "Bold" };
    oVal.fills = [{ type: "SOLID", color: colors.accentGreen }];
    oVal.x = 353 - oVal.width - 20;
    oVal.y = 22;
    card.appendChild(oVal);
  });

  // Botón Peligro RGPD
  createButton(s5, "Eliminar cuenta y datos (RGPD)", 20, 520, 353, 50, colors.dangerRed);

  createTabBar(s5, 3);

  // Centrar y enfocar las 5 vistas en el lienzo de Figma
  figma.viewport.scrollAndZoomIntoView(createdFrames);
  figma.closePlugin("¡5 vistas de PesoCoach generadas con éxito en el lienzo!");
}

main();

