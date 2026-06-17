require("dotenv").config();

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const { GoogleGenerativeAI } = require("@google/generative-ai");

admin.initializeApp();
const db = admin.firestore();

const GEMINI_API_KEY = process.env.GEMINI_API_KEY || functions.config().gemini?.api_key;
const genAI = new GoogleGenerativeAI(GEMINI_API_KEY);

/**
 * Generate quiz questions using Gemini AI
 * Called via callable function from the Flutter app
 */
exports.generateQuiz = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "You must be logged in to generate a quiz"
    );
  }

  const { category, difficulty, questionCount, customTopic } = data;

  if (!category || !difficulty || !questionCount) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Missing required parameters: category, difficulty, questionCount"
    );
  }

  const count = Math.min(Math.max(questionCount, 5), 50);
  const topic = customTopic || category;

  const prompt = `You are a quiz generation expert. Generate exactly ${count} multiple choice questions about "${topic}" at ${difficulty} level.

Requirements:
- Return ONLY valid JSON array, no markdown, no code fences
- Each question must have exactly 4 options
- One option must be marked as correctAnswer (exact text match)
- Include a brief explanation for the correct answer

JSON Structure:
[
  {
    "id": "q1",
    "question": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctAnswer": "Option B",
    "explanation": "Explanation why option B is correct"
  }
]

Generate ${count} questions for ${topic} at ${difficulty} level.`;

  try {
    const model = genAI.getGenerativeModel({ model: "gemini-pro" });
    const result = await model.generateContent(prompt);
    const response = result.response;
    const text = response.text();

    const cleaned = text
      .replace(/```json/g, "")
      .replace(/```/g, "")
      .trim();

    let questions;
    try {
      questions = JSON.parse(cleaned);
    } catch (e) {
      throw new functions.https.HttpsError(
        "internal",
        "Failed to parse AI response as JSON"
      );
    }

    if (!Array.isArray(questions) || questions.length === 0) {
      throw new functions.https.HttpsError(
        "internal",
        "AI returned invalid question format"
      );
    }

    const validated = questions
      .filter((q) => validateQuestion(q))
      .map((q, i) => ({
        ...q,
        id: q.id || `q${i + 1}`,
      }));

    if (validated.length < count * 0.5) {
      throw new functions.https.HttpsError(
        "internal",
        "Too many invalid questions generated"
      );
    }

    const quizId = db.collection("quizzes").doc().id;
    const quizData = {
      id: quizId,
      userId: context.auth.uid,
      category,
      difficulty,
      questionCount: validated.length,
      questions: validated,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      isCustomTopic: !!customTopic,
      customTopic: customTopic || null,
    };

    await db.collection("quizzes").doc(quizId).set(quizData);

    return {
      success: true,
      quizId,
      questions: validated,
    };
  } catch (error) {
    console.error("Gemini generation error:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Failed to generate quiz. Please try again."
    );
  }
});

/**
 * Get AI feedback on quiz performance
 */
exports.getQuizFeedback = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "You must be logged in"
    );
  }

  const { resultId } = data;

  if (!resultId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Missing resultId"
    );
  }

  try {
    const resultDoc = await db.collection("results").doc(resultId).get();
    if (!resultDoc.exists) {
      throw new functions.https.HttpsError("not-found", "Result not found");
    }

    const result = resultDoc.data();

    const prompt = `Analyze this quiz result and provide feedback:

Category: ${result.category}
Difficulty: ${result.difficulty}
Score: ${result.score}/${result.totalQuestions}
Percentage: ${result.percentage}%

Provide brief feedback (2-3 sentences) about:
1. Strong areas
2. Weak areas
3. Specific improvement suggestions
4. Recommended topics to study next`;

    const model = genAI.getGenerativeModel({ model: "gemini-pro" });
    const aiResult = await model.generateContent(prompt);
    const feedback = aiResult.response.text();

    return {
      success: true,
      feedback,
    };
  } catch (error) {
    console.error("Feedback generation error:", error);
    throw new functions.https.HttpsError(
      "internal",
      "Failed to generate feedback"
    );
  }
});

/**
 * Clean up old quiz data (runs daily)
 */
exports.cleanupOldQuizzes = functions.pubsub
  .schedule("0 0 * * *")
  .onRun(async (context) => {
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const oldQuizzes = await db
      .collection("quizzes")
      .where("createdAt", "<", thirtyDaysAgo)
      .get();

    const batch = db.batch();
    oldQuizzes.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();

    console.log(`Cleaned up ${oldQuizzes.size} old quizzes`);
  });

function validateQuestion(q) {
  if (!q.question || typeof q.question !== "string") return false;
  if (!Array.isArray(q.options) || q.options.length !== 4) return false;
  if (!q.correctAnswer || typeof q.correctAnswer !== "string") return false;
  if (!q.explanation || typeof q.explanation !== "string") return false;

  const hasCorrectOption = q.options.some(
    (opt) => opt.toLowerCase() === q.correctAnswer.toLowerCase()
  );
  if (!hasCorrectOption) return false;

  return true;
}
