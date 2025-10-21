// Script untuk test koneksi MongoDB
const { MongoClient } = require('mongodb');

const MONGODB_URI = 'mongodb://localhost:27017';

async function testConnection() {
  try {
    console.log('Mencoba koneksi ke MongoDB...');
    const client = await MongoClient.connect(MONGODB_URI, {
      serverSelectionTimeoutMS: 5000
    });

    console.log('✓ MongoDB berjalan dan dapat diakses!');

    // List databases
    const adminDb = client.db().admin();
    const dbs = await adminDb.listDatabases();

    console.log('\nDatabase yang tersedia:');
    dbs.databases.forEach(db => {
      console.log(`  - ${db.name}`);
    });

    // Check testdb
    const db = client.db('testdb');
    const collections = await db.listCollections().toArray();

    console.log('\nCollection di database "testdb":');
    if (collections.length === 0) {
      console.log('  (belum ada collection)');
    } else {
      collections.forEach(col => {
        console.log(`  - ${col.name}`);
      });
    }

    // Check titles collection
    const titlesCount = await db.collection('titles').countDocuments();
    console.log(`\nJumlah dokumen di collection "titles": ${titlesCount}`);

    if (titlesCount > 0) {
      console.log('\nContoh data di collection "titles":');
      const samples = await db.collection('titles').find({}).limit(3).toArray();
      samples.forEach((doc, idx) => {
        console.log(`  ${idx + 1}. ${doc.title}`);
      });
    }

    await client.close();
    process.exit(0);
  } catch (error) {
    console.error('✗ Error koneksi MongoDB:', error.message);
    process.exit(1);
  }
}

testConnection();
