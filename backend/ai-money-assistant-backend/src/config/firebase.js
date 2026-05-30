const path = require('path');
const fs = require('fs');
const { initializeApp, cert, getApps } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');

// const initFirebase = () => {
//   if (process.env.FCM_ENABLE === 'false') {
//     return null;
//   }

//   if (!getApps().length) {
//     const serviceAccountPath = path.resolve(process.cwd(), 'firebase-service-account.json');

//     if (!fs.existsSync(serviceAccountPath)) {
//       throw new Error('Không tìm thấy file firebase-service-account.json');
//     }

//     const serviceAccount = require(serviceAccountPath);

//     initializeApp({
//       credential: cert(serviceAccount),
//       projectId: process.env.FIREBASE_PROJECT_ID
//     });
//   }

//   return getMessaging();
// };
const initFirebase = () => {
  // Kiểm tra FCM có được bật không
  if (process.env.FCM_ENABLE !== 'true') {
    console.log('Firebase FCM is disabled (FCM_ENABLE != true)');
    return null;
  }

  // Chỉ khởi tạo một lần
  if (getApps().length > 0) {
    console.log('Firebase already initialized');
    return getMessaging();
  }

  let serviceAccount;

  // Cách 1: Đọc từ environment variable production
  if (process.env.FIREBASE_CREDENTIALS_BASE64) {
    try {
      const cleanBase64 = process.env.FIREBASE_CREDENTIALS_BASE64.replace(/\s/g, '');
      const credentialsJson = Buffer.from(cleanBase64, 'base64').toString();
      serviceAccount = JSON.parse(credentialsJson);
      console.log('Firebase credentials loaded from BASE64 env var');
    } catch (error) {
      console.error('Failed to parse Firebase credentials from BASE64:', error.message);
      return null;
    }
  }
  // Cách 2: Đọc từ file dev
  else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    try {
      const serviceAccountPath = path.resolve(process.cwd(), process.env.GOOGLE_APPLICATION_CREDENTIALS);
      console.log(`Reading Firebase credentials from file: ${serviceAccountPath}`);
      
      if (!fs.existsSync(serviceAccountPath)) {
        throw new Error(`File not found: ${serviceAccountPath}`);
      }
      
      serviceAccount = require(serviceAccountPath);
      console.log('Firebase credentials loaded from file');
    } catch (error) {
      console.error('Failed to load Firebase credentials from file:', error.message);
      return null;
    }
  }
  else {
    console.warn('No Firebase credentials found. Set FIREBASE_CREDENTIALS_BASE64 or GOOGLE_APPLICATION_CREDENTIALS');
    return null;
  }

  // Khởi tạo Firebase Admin
  try {
    initializeApp({
      credential: cert(serviceAccount),
      projectId: process.env.FIREBASE_PROJECT_ID || serviceAccount.project_id
    });
    console.log('Firebase Admin SDK initialized successfully');
    return getMessaging();
  } catch (error) {
    console.error('Failed to initialize Firebase:', error.message);
    return null;
  }
};

// Khởi tạo ngay khi file được require
const messaging = initFirebase();

module.exports = {
  initFirebase
};