import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import sessionRoutes from './routes/sessionRoutes.js';
import { connectDB } from './config/db.js';
import multer from 'multer';
import { spawn } from 'child_process';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

const upload = multer({ dest: path.join(__dirname, 'uploads/') });

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.json({ status: 'KADO backend is running' });
});

app.use('/api/sessions', sessionRoutes);

app.post('/api/ai/generate-quiz', upload.fields([{ name: 'image' }, { name: 'pdf' }]), (req, res) => {
  const imagePath = req.files.image ? req.files.image[0].path : null;
  const pdfPath = req.files.pdf ? req.files.pdf[0].path : null;

  if (!imagePath || !pdfPath) {
    return res.status(400).json({ error: 'Both image and PDF are required' });
  }

  const pythonProcess = spawn('python', [path.join(__dirname, '../ai/ai_quiz.py'), imagePath, pdfPath], { cwd: path.join(__dirname, '..') });

  let output = '';
  let errorOutput = '';

  pythonProcess.stdout.on('data', (data) => {
    output += data.toString();
  });

  pythonProcess.stderr.on('data', (data) => {
    errorOutput += data.toString();
  });

  pythonProcess.on('close', (code) => {
    if (code !== 0) {
      return res.status(500).json({ error: 'AI processing failed', details: errorOutput });
    }

    try {
      // Assume the last line is the quiz JSON
      const lines = output.trim().split('\n');
      const quizJson = lines[lines.length - 1];
      const quiz = JSON.parse(quizJson);
      res.json({ quiz });
    } catch (e) {
      res.status(500).json({ error: 'Failed to parse quiz', details: output });
    }
  });
});

connectDB()
  .then(() => {
    app.listen(port, () => console.log(`Server running on port ${port}`));
  })
  .catch((err) => {
    console.error('Failed to connect to MongoDB:', err);
    process.exit(1);
  });
