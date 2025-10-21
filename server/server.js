require('dotenv').config();
const express = require('express');
const { MongoClient } = require('mongodb');
const cors = require('cors');

const app = express();

// Configuration dari .env file
const PORT = process.env.PORT || 3000;
const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017';
const DB_NAME = process.env.DB_NAME || 'testdb';
const COLLECTION_NAME = process.env.COLLECTION_NAME || 'titles';

// Middleware
app.use(cors());
app.use(express.json());

let db;

// Connect to MongoDB
MongoClient.connect(MONGODB_URI)
  .then(client => {
    console.log('Connected to MongoDB');
    db = client.db(DB_NAME);
  })
  .catch(error => console.error('MongoDB connection error:', error));

// API endpoint untuk mengambil semua judul
app.get('/api/titles', async (req, res) => {
  try {
    const titles = await db.collection(COLLECTION_NAME).find({}).toArray();
    res.json(titles);
  } catch (error) {
    res.status(500).json({ error: 'Error fetching titles' });
  }
});

// API endpoint untuk menambah judul baru (opsional)
app.post('/api/titles', async (req, res) => {
  try {
    const { title } = req.body;
    const result = await db.collection(COLLECTION_NAME).insertOne({ title, createdAt: new Date() });
    res.json({ success: true, id: result.insertedId });
  } catch (error) {
    res.status(500).json({ error: 'Error adding title' });
  }
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
