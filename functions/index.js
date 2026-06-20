require("dotenv").config();

const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");
const { GoogleGenerativeAI } = require("@google/generative-ai");

admin.initializeApp();
const db = admin.firestore();

const GEMINI_API_KEY = process.env.GEMINI_API_KEY || null;
if (!GEMINI_API_KEY) {
  console.error("GEMINI_API_KEY not set. Set it in functions/.env or via 'firebase functions:config:set gemini.api_key=YOUR_KEY'");
}

const genAI = new GoogleGenerativeAI(GEMINI_API_KEY || "");
const MODEL = "gemini-2.5-flash";
const MAX_RETRIES = 3;
const TIMEOUT_MS = 30000;

function log(level, msg, data = {}) {
  const entry = { severity: level, message: msg, timestamp: new Date().toISOString(), ...data };
  console.log(JSON.stringify(entry));
}

function cacheKey(category, difficulty, count, customTopic) {
  return `${category}|${difficulty}|${count}|${customTopic || ""}`;
}

exports.generateQuiz = onCall({ cors: true, timeoutSeconds: 120 }, async (request) => {
  const startTime = Date.now();
  const uid = request.auth?.uid;
  log("INFO", "generateQuiz called", { uid, ...request.data });

  if (!request.auth) {
    throw new HttpsError("unauthenticated", "You must be logged in");
  }

  const { category, difficulty, questionCount, customTopic } = request.data;
  if (!category || !difficulty || !questionCount) {
    throw new HttpsError("invalid-argument", "Missing category, difficulty, or questionCount");
  }

  const count = Math.min(Math.max(questionCount, 5), 50);
  const topic = customTopic || category;

  try {
    if (!customTopic) {
      const cached = await db.collection("quizCache").doc(cacheKey(category, difficulty, count, null)).get();
      if (cached.exists) {
        log("INFO", "Cache hit", { category, difficulty, count, duration: Date.now() - startTime });
        return { success: true, quizId: cached.data().quizId, questions: cached.data().questions, fromCache: true };
      }
    }

    const prompt = `Generate exactly ${count} multiple choice questions about "${topic}" at ${difficulty} level. Return ONLY a valid JSON array. No markdown. No extra text. Each item: {"id":"q1","question":"...","options":["A","B","C","D"],"correctAnswer":"A","explanation":"..."}`;

    let lastError = null;
    let questions = null;

    for (let attempt = 0; attempt < MAX_RETRIES; attempt++) {
      try {
        const model = genAI.getGenerativeModel({
          model: MODEL,
          generationConfig: {
            responseMimeType: "application/json",
            temperature: 0.7,
            maxOutputTokens: 8192,
          },
        });

        const result = await Promise.race([
          model.generateContent(prompt),
          new Promise((_, reject) => setTimeout(() => reject(new Error("Gemini timeout")), TIMEOUT_MS)),
        ]);

        const text = result.response.text();
        const cleaned = text.replace(/```json?/g, "").replace(/```/g, "").trim();
        const parsed = JSON.parse(cleaned);

        if (!Array.isArray(parsed) || parsed.length === 0) {
          throw new Error("Empty or invalid response array");
        }

        const validated = parsed.filter((q) => validateQuestion(q)).map((q, i) => ({
          ...q,
          id: q.id || `q${i + 1}`,
        }));

        if (validated.length < Math.ceil(count * 0.5)) {
          throw new Error(`Only ${validated.length}/${count} valid questions`);
        }

        questions = validated;
        break;
      } catch (e) {
        lastError = e;
        log("WARN", `Attempt ${attempt + 1} failed`, { error: e.message });
        if (attempt < MAX_RETRIES - 1) {
          await new Promise((r) => setTimeout(r, (attempt + 1) * 1000));
        }
      }
    }

    if (!questions) {
      log("ERROR", "All retries exhausted", { error: lastError?.message });
      throw new HttpsError("internal", "Failed to generate quiz after retries");
    }

    const quizId = db.collection("quizzes").doc().id;
    const quizData = {
      id: quizId,
      userId: uid,
      category,
      difficulty,
      questionCount: questions.length,
      questions,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      isCustomTopic: !!customTopic,
      customTopic: customTopic || null,
    };

    await db.collection("quizzes").doc(quizId).set(quizData);

    if (!customTopic) {
      await db.collection("quizCache").doc(cacheKey(category, difficulty, count, null)).set({
        quizId,
        category,
        difficulty,
        count,
        questions,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    log("INFO", "Quiz generated", { quizId, count: questions.length, duration: Date.now() - startTime });

    return { success: true, quizId, questions, fromCache: false };
  } catch (error) {
    log("ERROR", "Generation failed", { error: error.message, duration: Date.now() - startTime });
    throw new HttpsError("internal", "Failed to generate quiz");
  }
});

exports.getQuizFeedback = onCall({ cors: true }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "You must be logged in");
  }

  const { resultId } = request.data;
  if (!resultId) {
    throw new HttpsError("invalid-argument", "Missing resultId");
  }

  try {
    const resultDoc = await db.collection("results").doc(resultId).get();
    if (!resultDoc.exists) {
      throw new HttpsError("not-found", "Result not found");
    }

    const result = resultDoc.data();
    const prompt = `Analyze this quiz: Category: ${result.category}, Difficulty: ${result.difficulty}, Score: ${result.score}/${result.totalQuestions} (${result.percentage}%). Give 2-3 sentence feedback: strong areas, weak areas, and what to study next.`;

    const model = genAI.getGenerativeModel({ model: MODEL });
    const aiResult = await model.generateContent(prompt);
    const feedback = aiResult.response.text();

    return { success: true, feedback };
  } catch (error) {
    log("ERROR", "Feedback generation error", { error: error.message });
    throw new HttpsError("internal", "Failed to generate feedback");
  }
});

exports.cleanupOldQuizzes = onSchedule("every 24 hours", async () => {
  const thirtyDaysAgo = new Date();
  thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

  const [oldQuizzes, oldCache] = await Promise.all([
    db.collection("quizzes").where("createdAt", "<", thirtyDaysAgo).get(),
    db.collection("quizCache").where("createdAt", "<", thirtyDaysAgo).get(),
  ]);

  const batch = db.batch();
  oldQuizzes.forEach((doc) => batch.delete(doc.ref));
  oldCache.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();

  log("INFO", "Cleanup completed", { quizzesDeleted: oldQuizzes.size, cacheDeleted: oldCache.size });
});

function validateQuestion(q) {
  if (!q.question || typeof q.question !== "string") return false;
  if (!Array.isArray(q.options) || q.options.length !== 4) return false;
  if (!q.correctAnswer || typeof q.correctAnswer !== "string") return false;
  if (!q.explanation || typeof q.explanation !== "string") return false;
  const hasCorrectOption = q.options.some((opt) => opt.toLowerCase() === q.correctAnswer.toLowerCase());
  return hasCorrectOption;
}
