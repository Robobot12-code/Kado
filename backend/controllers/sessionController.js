import Session from '../models/Session.js';
import { getMoodFromFocus, generateAdaptiveChunks, generateQuiz } from '../services/learningService.js';

export const createSession = async (req, res) => {
  try {
    const { content, focusScore, userId } = req.body;

    if (!content || typeof focusScore !== 'number' || !userId) {
      return res.status(400).json({ error: 'Missing required session fields.' });
    }

    const mood = getMoodFromFocus(focusScore);
    const chunks = generateAdaptiveChunks(content, mood);
    const quiz = generateQuiz();

    const session = await Session.create({
      userId,
      content,
      mood,
      chunks,
      quiz,
    });

    res.json(session);
  } catch (err) {
    console.error('createSession error:', err);
    res.status(500).json({ error: err.message });
  }
};

export const getSessions = async (req, res) => {
  try {
    const sessions = await Session.find().sort({ createdAt: -1 });
    res.json(sessions);
  } catch (err) {
    console.error('getSessions error:', err);
    res.status(500).json({ error: err.message });
  }
};
