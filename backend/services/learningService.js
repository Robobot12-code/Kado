export function getMoodFromFocus(score) {
  if (score > 70) return 'focused';
  if (score > 40) return 'confused';
  return 'tired';
}

export function splitIntoChunks(text) {
  return text
    .split(/(?<=[.!?])\s+/)
    .filter((segment) => segment.trim().length > 0)
    .slice(0, 15);
}

export function generateAdaptiveChunks(text, mood) {
  const chunks = splitIntoChunks(text);

  return chunks.map((c) => {
    if (mood === 'focused') return c;
    if (mood === 'confused') return `Simplified: ${c}`;
    return `Quick: ${c.split('.')[0]}`;
  });
}

export function generateQuiz() {
  return [
    {
      question: 'What is the main idea?',
      options: ['A', 'B', 'C'],
      correct: 0,
    },
  ];
}
