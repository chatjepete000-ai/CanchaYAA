// ================================================================
// RESPALDO DE FIRESTORE (gratis, funciona con el plan Spark)
// ================================================================
//
// Descarga TODAS las colecciones y subcolecciones de Firestore a un
// archivo JSON con fecha, por ejemplo: respaldo_2026-12-01.json
//
// Uso (desde esta carpeta, tool/respaldo):
//   npm install
//   node respaldo_firestore.mjs "C:\Respaldos\canchaya-llave.json"
//
// La llave es la "clave privada" de la cuenta de servicio
// (Configuración del proyecto > Cuentas de servicio). Da acceso total
// a la base de datos: guárdala FUERA del proyecto y nunca la subas.
//
// Solo LEE la base de datos; no modifica ni borra nada.
// ================================================================

import { readFileSync, writeFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import {
  getFirestore, Timestamp, GeoPoint, DocumentReference,
} from 'firebase-admin/firestore';

const keyPath = process.argv[2];
const useEmulator = !!process.env.FIRESTORE_EMULATOR_HOST;

if (!keyPath && !useEmulator) {
  console.error('Falta la ruta de la llave. Ejemplo:');
  console.error('  node respaldo_firestore.mjs "C:\\Respaldos\\canchaya-llave.json"');
  process.exit(1);
}

let projectId = process.env.GCLOUD_PROJECT || 'demo-canchaya';
if (keyPath) {
  const key = JSON.parse(readFileSync(keyPath, 'utf8'));
  projectId = key.project_id;
  initializeApp({ credential: cert(key), projectId });
} else {
  initializeApp({ projectId });
}
const db = getFirestore();

// Convierte los tipos especiales de Firestore a algo que JSON entienda.
function toJson(value) {
  if (value === null || value === undefined) return value ?? null;
  if (value instanceof Timestamp) return { _tipo: 'fecha', valor: value.toDate().toISOString() };
  if (value instanceof GeoPoint) return { _tipo: 'ubicacion', lat: value.latitude, lng: value.longitude };
  if (value instanceof DocumentReference) return { _tipo: 'referencia', ruta: value.path };
  if (Buffer.isBuffer(value) || value instanceof Uint8Array) {
    return { _tipo: 'bytes', base64: Buffer.from(value).toString('base64') };
  }
  if (Array.isArray(value)) return value.map(toJson);
  if (typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, toJson(v)]));
  }
  return value;
}

let totalDocs = 0;
const resumen = {};

async function dumpCollection(colRef) {
  const snap = await colRef.get();
  const out = {};
  for (const doc of snap.docs) {
    totalDocs++;
    const top = colRef.path.split('/')[0];
    resumen[top] = (resumen[top] || 0) + 1;
    const entry = { datos: toJson(doc.data()) };
    const subs = await doc.ref.listCollections();
    if (subs.length) {
      entry.subcolecciones = {};
      for (const sub of subs) entry.subcolecciones[sub.id] = await dumpCollection(sub);
    }
    out[doc.id] = entry;
  }
  return out;
}

const fecha = new Date().toISOString().slice(0, 10);
console.log(`Respaldando el proyecto ${projectId}...`);

const colecciones = {};
for (const col of await db.listCollections()) {
  process.stdout.write(`  ${col.id}... `);
  colecciones[col.id] = await dumpCollection(col);
  console.log('listo');
}

const respaldo = {
  proyecto: projectId,
  fecha: new Date().toISOString(),
  totalDocumentos: totalDocs,
  documentosPorColeccion: resumen,
  colecciones,
};

const archivo = `respaldo_${fecha}.json`;
writeFileSync(archivo, JSON.stringify(respaldo, null, 2), 'utf8');

console.log('\nDocumentos por colección:');
for (const [k, v] of Object.entries(resumen)) console.log(`  ${k}: ${v}`);
console.log(`\nListo: ${totalDocs} documentos guardados en ${archivo}`);
