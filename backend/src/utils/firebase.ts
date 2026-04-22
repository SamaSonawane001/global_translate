import admin from 'firebase-admin';
import fs from 'fs';
import path from 'path';

if (!admin.apps.length) {
  const serviceAccountPath = path.join(__dirname, '../serviceAccountKey.json');

  let serviceAccount;

  // ✅ 1. ENV check
  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
  }

  // ✅ 2. File check
  else if (fs.existsSync(serviceAccountPath)) {
    const file = fs.readFileSync(serviceAccountPath, 'utf8');
    serviceAccount = JSON.parse(file);
  }

  // ❌ If not found
  else {
    console.error('❌ Firebase key not found at:', serviceAccountPath);
    throw new Error('Firebase credentials missing');
  }

  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount as any),
  });

  console.log('✅ Firebase connected');
}

export default admin;