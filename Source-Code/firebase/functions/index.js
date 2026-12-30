const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

/**
 * Callable Function: syncUserProgress
 * Validates and atomically updates learning_progress/{uid} and users/{uid}.
 */
exports.syncUserProgress = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
  const uid = request.auth.uid;
  const payload = request.data || {};
  const completedLessonIds = Array.isArray(payload.completedLessonIds)
    ? payload.completedLessonIds.filter((x) => typeof x === 'string')
    : [];
  const totalModules = Math.max(1, Number(payload.totalModules || 9));
  const completedModules = Math.min(totalModules, completedLessonIds.length);
  const nowIso = new Date().toISOString();

  const progressDoc = {
    userId: uid,
    completedLessonIds,
    completedModules,
    totalModules,
    streakDays: Math.max(0, Number(payload.streakDays || 0)),
    hoursLearned: Math.max(0, Number(payload.hoursLearned || 0)),
    favoriteLessonIds: Array.isArray(payload.favoriteLessonIds)
      ? payload.favoriteLessonIds
      : [],
    updatedAt: nowIso,
  };

  const batch = db.batch();
  batch.set(db.collection('learning_progress').doc(uid), progressDoc, {
    merge: true,
  });
  batch.set(
    db.collection('users').doc(uid),
    { learningProgress: progressDoc, updatedAt: nowIso },
    { merge: true }
  );
  await batch.commit();

  return {
    status: 'synced',
    uid,
    completedModules,
    totalModules,
    syncedAt: nowIso,
  };
});

/**
 * Callable Function: computeAssessmentReport
 * Computes Pre vs Post learning improvement %, weak topics (<75%),
 * and stores a verified summary document in the results collection.
 */
exports.computeAssessmentReport = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
  const uid = request.auth.uid;
  const preScore = Number(request.data?.prePercent ?? 0);
  const postScore = Number(request.data?.postPercent ?? 0);
  const topicScores = request.data?.topicScores || {};
  const improvementPercent = Math.round(postScore - preScore);
  const weakAreas = Object.entries(topicScores)
    .filter(([, pct]) => Number(pct) < 75)
    .map(([topic]) => topic);

  const report = {
    userId: uid,
    topicTitle: 'Pre vs Post Assessment Report',
    score: Math.round(postScore),
    totalQuestions: 100,
    prePercent: preScore,
    postPercent: postScore,
    improvementPercent,
    weakAreas,
    completedAt: new Date().toISOString(),
  };

  const ref = await db.collection('results').add(report);
  return { id: ref.id, ...report };
});

/**
 * Callable Function: dispatchStudyReminder
 * Evaluates user notification settings and returns a tailored reminder payload.
 */
exports.dispatchStudyReminder = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Authentication is required.');
  }
  const uid = request.auth.uid;
  const progressSnap = await db.collection('learning_progress').doc(uid).get();
  const progress = progressSnap.exists ? progressSnap.data() : {};
  const completed = Number(progress.completedModules || 0);
  const total = Number(progress.totalModules || 9);
  const remaining = Math.max(0, total - completed);

  return {
    uid,
    remainingLessons: remaining,
    title:
      remaining > 0
        ? `Continue LICENSIA Learning (${remaining} lessons left)`
        : 'All LICENSIA Lessons Completed!',
    message:
      remaining > 0
        ? `You have finished ${completed}/${total} lessons. Complete one short lesson today to build your streak.`
        : 'Great work! Take a quiz or review your saved personal notes.',
    generatedAt: new Date().toISOString(),
  };
});

/**
 * Firestore Trigger: onQuizResultCreated
 * Updates the user's quiz summary metrics whenever a new document is added to results/{resultId}.
 */
exports.onQuizResultCreated = onDocumentCreated(
  'results/{resultId}',
  async (event) => {
    const data = event.data?.data();
    if (!data || !data.userId) return;

    const uid = data.userId;
    const score = Number(data.score || 0);
    const total = Math.max(1, Number(data.totalQuestions || 1));
    const percentage = Math.round((score / total) * 100);

    await db
      .collection('learning_progress')
      .doc(uid)
      .set(
        {
          lastQuizTopic: data.topicTitle || 'Quiz',
          lastQuizPercent: percentage,
          lastQuizAt: data.completedAt || new Date().toISOString(),
        },
        { merge: true }
      );
  }
);
