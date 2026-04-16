import cv2
import face_recognition
import PyPDF2
import openai
import sys
import os

# Set your OpenAI API key
openai.api_key = 'your_openai_api_key_here'

def detect_faces(image_path):
    """
    Detect faces in an image and return the number of faces detected.
    """
    try:
        image = face_recognition.load_image_file(image_path)
        face_locations = face_recognition.face_locations(image)
        num_faces = len(face_locations)
        print(f"Number of faces detected: {num_faces}")
        return num_faces
    except Exception as e:
        print(f"Error detecting faces: {e}")
        return 0

def read_pdf(pdf_path):
    """
    Read text from a PDF file.
    """
    try:
        with open(pdf_path, 'rb') as file:
            reader = PyPDF2.PdfReader(file)
            text = ""
            for page in reader.pages:
                text += page.extract_text()
            return text
    except Exception as e:
        print(f"Error reading PDF: {e}")
        return ""

def generate_quiz(text, num_questions=5):
    """
    Generate a quiz from the text using OpenAI.
    """
    if not text:
        return "No text available to generate quiz."

    prompt = f"Based on the following text, generate a quiz with {num_questions} multiple-choice questions. Each question should have 4 options, with one correct answer. Format as JSON array of objects, each with 'question', 'options' (array of 4 strings), 'correct' (index 0-3).\n\nText:\n{text[:2000]}"  # Limit text to avoid token limit

    try:
        response = openai.ChatCompletion.create(
            model="gpt-3.5-turbo",
            messages=[
                {"role": "system", "content": "You are a helpful assistant that generates quizzes."},
                {"role": "user", "content": prompt}
            ],
            max_tokens=1500
        )
        quiz = response.choices[0].message.content.strip()
        return quiz
    except Exception as e:
        print(f"Error generating quiz: {e}")
        return "Failed to generate quiz."

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python ai_quiz.py <image_path> <pdf_path>")
        sys.exit(1)

    image_path = sys.argv[1]
    pdf_path = sys.argv[2]

    if not os.path.exists(image_path):
        print(f"Image file not found: {image_path}")
        sys.exit(1)

    if not os.path.exists(pdf_path):
        print(f"PDF file not found: {pdf_path}")
        sys.exit(1)

    # Detect faces
    num_faces = detect_faces(image_path)

    # Read PDF
    text = read_pdf(pdf_path)
    print(f"Extracted text length: {len(text)} characters")

    # Generate quiz
    quiz = generate_quiz(text)
    print("Generated Quiz:")
    print(quiz)