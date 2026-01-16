const express = require('express');
const router = express.Router();
const MentalController = require('../controllers/mental.controller'); // ✅ correct path

// Existing status route
router.get('/status', MentalController.status);

// Your new route
router.get('/emotions/:emotion', MentalController.getEmotionsByName);
router.get('/emotions', MentalController.getEmotions);
router.get('/exercises/:emotion_id', MentalController.getExercisesByEmotion);
router.get('/exercises/user/:user_id', MentalController.getExercisesByUserHistory);
router.get('/history/user/:user_id', MentalController.getUserEmotionHistory);
router.get('/trend/user/:user_id', MentalController.getWeeklyTrend);
router.post('/user_emotion', MentalController.addUserEmotion);
router.get('/trend/graph/:user_id', MentalController.getWeeklyMoodGraphWithEmotion);

module.exports = router;
