/**
 * Herramienta de sincronización administrativa del Catálogo de Ejercicios en Casa
 * a Cloud Firestore (colección 'exercise_catalog').
 * 
 * Uso:
 *   node tools/sync_catalog_to_firestore.js
 * 
 * Si se usa contra emulador de Firestore:
 *   $env:FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"; node tools/sync_catalog_to_firestore.js
 */

const fs = require('fs');
const path = require('path');

// Intentar cargar firebase-admin desde functions/node_modules o global
let admin;
try {
  admin = require('../functions/node_modules/firebase-admin');
} catch (e) {
  try {
    admin = require('firebase-admin');
  } catch (err) {
    console.error('Error: firebase-admin no está disponible. Ejecuta npm install en functions/');
    process.exit(1);
  }
}

// Buscar credenciales de servicio si existen
const possibleKeys = [
  path.resolve(__dirname, 'serviceAccountKey.json'),
  path.resolve(__dirname, '../serviceAccountKey.json'),
  path.resolve(__dirname, '../functions/serviceAccountKey.json')
];

let serviceAccount = null;
for (const keyPath of possibleKeys) {
  if (fs.existsSync(keyPath)) {
    serviceAccount = require(keyPath);
    console.log(`🔑 Usando clave de servicio: ${keyPath}`);
    break;
  }
}

// Inicializar Firebase Admin
if (!admin.apps.length) {
  const config = {
    projectId: 'peso-coach'
  };
  if (serviceAccount) {
    config.credential = admin.credential.cert(serviceAccount);
  }
  admin.initializeApp(config);
}

const db = admin.firestore();

async function syncCatalog() {
  const seedPath = path.resolve(__dirname, '../PesoCoach/Resources/home_exercise_catalog_seed.json');
  if (!fs.existsSync(seedPath)) {
    console.error(`❌ No se encontró el archivo de semilla en: ${seedPath}`);
    process.exit(1);
  }

  const rawData = fs.readFileSync(seedPath, 'utf8');
  const exercises = JSON.parse(rawData);

  console.log(`📦 Leyendo semilla: ${exercises.length} ejercicios encontrados.`);

  if (exercises.length !== 60) {
    console.warn(`⚠️ Advertencia: Se esperaban 60 ejercicios y se encontraron ${exercises.length}.`);
  }

  const collectionRef = db.collection('exercise_catalog');
  const batch = db.batch();

  let count = 0;
  for (const ex of exercises) {
    if (!ex.id) {
      console.error('❌ Ejercicio sin id:', ex);
      continue;
    }

    const docRef = collectionRef.doc(ex.id);
    const dataToSave = {
      displayName: ex.displayName,
      category: ex.category,
      homeEquipment: ex.homeEquipment,
      isSilentApartmentFriendly: Boolean(ex.isSilentApartmentFriendly),
      primaryMuscle: ex.primaryMuscle,
      cameraAngle: ex.cameraAngle,
      videoStoragePath: ex.videoStoragePath,
      posterStoragePath: ex.posterStoragePath,
      technicalCues: ex.technicalCues,
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    };

    batch.set(docRef, dataToSave, { merge: true });
    count++;
  }

  console.log(`🚀 Sincronizando ${count} ejercicios en lote (batch commit)...`);
  await batch.commit();
  console.log(`✅ ¡Éxito! ${count} ejercicios sincronizados correctamente en la colección 'exercise_catalog'.`);
}

syncCatalog().catch(err => {
  console.error('❌ Error durante la sincronización a Firestore:', err);
  process.exit(1);
});

