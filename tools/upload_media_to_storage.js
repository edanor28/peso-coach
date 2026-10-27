/**
 * Herramienta de subida de archivos multimedia a Firebase Cloud Storage.
 * Lee automáticamente la API_KEY, PROJECT_ID y STORAGE_BUCKET desde GoogleService-Info.plist.
 * 
 * Uso:
 *   node tools/upload_media_to_storage.js
 *   node tools/upload_media_to_storage.js "C:\Users\Edu\Desktop\ejerciciosPoster"
 */

const fs = require('fs');
const path = require('path');

// 1. Extraer credenciales desde GoogleService-Info.plist
function loadFirebaseConfigFromPlist() {
  const plistPath = path.resolve(__dirname, '../GoogleService-Info.plist');
  const altPlistPath = path.resolve(__dirname, '../PesoCoach/Resources/GoogleService-Info.plist');
  
  const targetPath = fs.existsSync(plistPath) ? plistPath : altPlistPath;
  if (!fs.existsSync(targetPath)) {
    throw new Error('No se encontró GoogleService-Info.plist en el proyecto.');
  }

  const content = fs.readFileSync(targetPath, 'utf8');
  
  const extractKey = (key) => {
    const match = content.match(new RegExp(`<key>${key}</key>\\s*<string>([^<]+)</string>`));
    return match ? match[1].trim() : null;
  };

  const apiKey = extractKey('API_KEY');
  const projectId = extractKey('PROJECT_ID');
  const storageBucket = extractKey('STORAGE_BUCKET');

  if (!apiKey || !projectId || !storageBucket) {
    throw new Error('Faltan claves esenciales en GoogleService-Info.plist (API_KEY, PROJECT_ID o STORAGE_BUCKET).');
  }

  return { apiKey, projectId, storageBucket };
}

// 2. Obtener Token de Autenticación de Firebase Auth con la API Key
async function getAuthToken(apiKey) {
  const url = `https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${apiKey}`;
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ returnSecureToken: true })
  });

  const data = await response.json();
  if (!response.ok || !data.idToken) {
    throw new Error(`Fallo en autenticación con API Key: ${data.error?.message || response.statusText}`);
  }

  return data.idToken;
}

// 3. Explorar archivos en directorio
function findMediaFiles(dir, fileList = []) {
  if (!fs.existsSync(dir)) return fileList;
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      findMediaFiles(fullPath, fileList);
    } else {
      const lower = entry.name.toLowerCase();
      if (lower.endsWith('_poster.webp') || lower.endsWith('_loop.mp4')) {
        fileList.push({
          fullPath,
          fileName: entry.name,
          isPoster: lower.endsWith('_poster.webp'),
          isVideo: lower.endsWith('_loop.mp4'),
          sizeBytes: fs.statSync(fullPath).size
        });
      }
    }
  }
  return fileList;
}

async function main() {
  const config = loadFirebaseConfigFromPlist();
  console.log('============================================================');
  console.log('PESOCOACH - SINCRONIZADOR A FIREBASE CLOUD STORAGE');
  console.log('============================================================');
  console.log(`Proyecto: ${config.projectId}`);
  console.log(`Bucket:   ${config.storageBucket}`);
  console.log(`API Key:  ${config.apiKey.substring(0, 10)}... (cargada desde GoogleService-Info.plist)`);
  console.log('------------------------------------------------------------');

  // Buscar carpeta de medios
  let inputDir = process.argv[2];
  if (!inputDir) {
    const userProfile = process.env.USERPROFILE || '';
    const candidateDirs = [
      path.resolve(userProfile, 'Desktop/ejerciciosPoster'),
      path.resolve(userProfile, 'Desktop/ejerciciosPoster/archivos'),
      path.resolve(__dirname, '../media')
    ];
    for (const dir of candidateDirs) {
      if (fs.existsSync(dir)) {
        inputDir = dir;
        break;
      }
    }
  }

  if (!inputDir || !fs.existsSync(inputDir)) {
    console.log('❌ No se encontró ninguna carpeta con archivos multimedia.');
    console.log('Uso: node tools/upload_media_to_storage.js "C:\\Ruta\\A\\Tus\\Posters"');
    return;
  }

  console.log(`📁 Carpeta de origen: ${inputDir}`);
  const mediaFiles = findMediaFiles(inputDir);
  console.log(`🎯 Archivos detectados: ${mediaFiles.length} (${mediaFiles.filter(f => f.isPoster).length} posters, ${mediaFiles.filter(f => f.isVideo).length} vídeos)`);

  if (mediaFiles.length === 0) {
    console.log('⚠️  No hay archivos terminados en _poster.webp o _loop.mp4 para subir.');
    return;
  }

  console.log('\n🔑 Obteniendo sesión de Firebase con la API Key...');
  const idToken = await getAuthToken(config.apiKey);
  console.log('✅ Sesión autenticada correctamente.\n');

  let uploaded = 0;
  let skipped = 0;
  let failed = 0;

  for (let i = 0; i < mediaFiles.length; i++) {
    const file = mediaFiles[i];
    const subfolder = file.isPoster ? 'exercises/posters' : 'exercises/videos';
    const remotePath = `${subfolder}/${file.fileName}`;
    const contentType = file.isPoster ? 'image/webp' : 'video/mp4';

    process.stdout.write(`[${i + 1}/${mediaFiles.length}] Subiendo ${file.fileName}... `);

    try {
      // 1. Verificar si ya existe en Firebase Storage
      const checkUrl = `https://firebasestorage.googleapis.com/v0/b/${config.storageBucket}/o/${encodeURIComponent(remotePath)}`;
      const checkRes = await fetch(checkUrl, {
        headers: { 'Authorization': `Firebase ${idToken}` }
      });

      if (checkRes.status === 200) {
        console.log('⏭️  Ya existe en Storage (omitido).');
        skipped++;
        continue;
      }

      if (checkRes.status === 404) {
        const errJson = await checkRes.json();
        // Si el bucket completo no existe, el error suele indicar 'Not Found' para el bucket
        if (errJson?.error?.message === 'Not Found.' && !errJson?.error?.details) {
          // Intentar verificar el bucket
        }
      }

      // 2. Subida del archivo vía HTTP POST a Firebase Storage REST API
      const fileBuffer = fs.readFileSync(file.fullPath);
      const uploadUrl = `https://firebasestorage.googleapis.com/v0/b/${config.storageBucket}/o?uploadType=media&name=${encodeURIComponent(remotePath)}`;
      
      const uploadRes = await fetch(uploadUrl, {
        method: 'POST',
        headers: {
          'Authorization': `Firebase ${idToken}`,
          'Content-Type': contentType,
          'Content-Length': fileBuffer.length.toString()
        },
        body: fileBuffer
      });

      if (uploadRes.status === 404) {
        console.log('\n\n❌ ERROR: El bucket de Storage aún no ha sido activado en tu proyecto Firebase.');
        console.log('👉 Entra en: https://console.firebase.google.com/project/' + config.projectId + '/storage');
        console.log('👉 Pulsa en "Comenzar" (Get Started), elige ubicación (ej. europe-west1) y finaliza.');
        return;
      }

      if (!uploadRes.ok) {
        const errData = await uploadRes.json();
        console.log(`❌ Error (${uploadRes.status}): ${errData.error?.message || uploadRes.statusText}`);
        failed++;
      } else {
        console.log(`✅ Subido (${(file.sizeBytes / 1024).toFixed(1)} KB)`);
        uploaded++;
      }
    } catch (err) {
      console.log(`❌ Fallo: ${err.message}`);
      failed++;
    }
  }

  console.log('\n============================================================');
  console.log('RESUMEN');
  console.log(`Subidos:   ${uploaded}`);
  console.log(`Omitidos:  ${skipped}`);
  console.log(`Fallidos:  ${failed}`);
  console.log('============================================================\n');
}

main().catch(err => {
  console.error('\n❌ Error:', err.message);
  process.exit(1);
});
