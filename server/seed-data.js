// Script untuk menambah sample data ke MongoDB
const { MongoClient } = require('mongodb');

const MONGODB_URI = 'mongodb://localhost:27017';
const DB_NAME = 'testdb';
const COLLECTION_NAME = 'titles';

async function seedData() {
  try {
    console.log('Connecting to MongoDB...');
    const client = await MongoClient.connect(MONGODB_URI);
    const db = client.db(DB_NAME);
    const collection = db.collection(COLLECTION_NAME);

    // Sample data
    const sampleTitles = [
      { title: 'Belajar Angular 19', createdAt: new Date() },
      { title: 'Integrasi MongoDB dengan Angular', createdAt: new Date() },
      { title: 'Membuat REST API dengan Express', createdAt: new Date() },
      { title: 'Tutorial TypeScript untuk Pemula', createdAt: new Date() },
      { title: 'Membangun Aplikasi Full Stack', createdAt: new Date() }
    ];

    console.log('Menambahkan sample data...');
    const result = await collection.insertMany(sampleTitles);

    console.log(`✓ Berhasil menambahkan ${result.insertedCount} dokumen!`);

    // Tampilkan data yang ditambahkan
    const allTitles = await collection.find({}).toArray();
    console.log('\nData di collection "titles":');
    allTitles.forEach((doc, idx) => {
      console.log(`  ${idx + 1}. ${doc.title}`);
    });

    await client.close();
    console.log('\nSelesai!');
  } catch (error) {
    console.error('Error:', error.message);
  }
}

seedData();
