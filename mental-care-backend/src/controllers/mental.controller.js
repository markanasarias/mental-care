const db = require('../config/db');

exports.status = (req, res) => {
  res.json({
    success: true,
    app: 'Mental Care Backend',
    message: 'API is healthy and running',
  });
};

exports.getEmotionsByName = (req, res) => {
  const { emotion } = req.params;

  if (!emotion) {
    return res.status(400).json({
      message: 'Emotion is required',
      status: 400,
      result: null,
      description: 'Please provide an emotion parameter'
    });
  }

  const sql = 'SELECT * FROM emotions WHERE emotion = ? ORDER BY created_at DESC LIMIT 1';
  db.query(sql, [emotion], (err, results) => {
    if (err) {
      console.error(err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null,
        description: 'An error occurred while fetching the emotion'
      });
    }

    const emotionData = results.length > 0 ? results[0] : null;

    res.json({
      message: emotionData ? 'Emotion fetched successfully' : 'Emotion not found',
      status: emotionData ? 200 : 404,
      result: emotionData,
      description: emotionData
        ? `Found emotion "${emotion}"`
        : `No record found for emotion "${emotion}"`
    });
  });
};

exports.getEmotions= (req, res) => {
  const sql = 'SELECT * FROM emotions ORDER BY created_at DESC';
  db.query(sql, (err, results) => {
    if (err) {
      console.error(err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null,
        description: 'An error occurred while fetching the emotions'
      });
    }

    res.json({
      message: results.length > 0 ? 'Emotions fetched successfully' : 'No emotions found',
      status: results.length > 0 ? 200 : 404,
      result: results.length > 0 ? results : null,
      description: results.length > 0
        ? `Found ${results.length} record(s)`
        : 'No emotions exist in the database'
    });
  });
};



exports.getExercisesByEmotion = (req, res) => {
  const { emotion_id } = req.params;

  if (!emotion_id) {
    return res.status(400).json({
      message: 'emotion_id is required',
      status: 400,
      result: null,
      description: 'Missing emotion_id parameter',
    });
  }

  const sql = `
    SELECT *
    FROM exercises
    WHERE emotion_id = ?
    ORDER BY created_at DESC
  `;

  db.query(sql, [emotion_id], (err, results) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null,
        description: err.message,
      });
    }

    res.status(200).json({
      message: 'Exercises fetched successfully',
      status: 200,
      result: results, // ✅ THIS maps to ResponseModel.result
      description: 'Exercises list by emotion',
    });
  });
};


exports.getExercisesByUserHistory = (req, res) => {
  const { user_id } = req.params;

  if (!user_id) {
    return res.status(400).json({
      message: 'user_id is required',
      status: 400,
      result: null,
      description: 'Missing user_id parameter',
    });
  }

  const sql = `
    SELECT 
        ex.id, 
        ex.title, 
        ex.subtitle, 
        ex.duration_minutes, 
        ex.icon, 
        ex.gradient_start, 
        ex.gradient_end,
        em.emotion AS feeling,
        ue.created_at AS logged_at
    FROM user_emotions ue
    JOIN emotions em ON ue.emotion_id = em.id
    JOIN exercises ex ON ex.emotion_id = em.id
    WHERE ue.user_id = ?
    ORDER BY ue.created_at DESC
  `;

  db.query(sql, [user_id], (err, results) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null,
        description: err.message,
      });
    }

    res.status(200).json({
      message: 'Exercises fetched successfully',
      status: 200,
      result: results, 
      description: 'Exercises list based on user emotion history',
    });
  });
};


exports.getUserEmotionHistory = (req, res) => {
  const { user_id } = req.params;

  if (!user_id) {
    return res.status(400).json({
      message: 'user_id is required',
      status: 400,
      result: null,
      description: 'Missing user_id parameter',
    });
  }

  const sql = `
    SELECT ue.id,
       ue.user_id,
       ue.emotion_id,
       e.emotion AS feeling,
       ue.created_at
FROM user_emotions ue
INNER JOIN (
    -- Get the latest created_at for the specific user
    SELECT user_id, MAX(created_at) AS latest_created
    FROM user_emotions
    WHERE user_id = ?
    GROUP BY user_id
) latest ON ue.user_id = latest.user_id AND ue.created_at = latest.latest_created
JOIN emotions e ON ue.emotion_id = e.id
WHERE ue.user_id = ?;
;
  `;

  db.query(sql, [user_id, user_id], (err, results) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null,
        description: err.message,
      });
    }

    res.status(200).json({
      message: 'Latest emotion fetched successfully',
      status: 200,
      result: results,
      description: `Latest emotion record for user ${user_id}`,
    });
  });
};


exports.getWeeklyTrend = (req, res) => {
  const { user_id } = req.params;

  if (!user_id) {
    return res.status(400).json({
      message: 'user_id is required',
      status: 400,
      result: null
    });
  }

  const sql = `
    SELECT 
        current_week.total AS current_count,
        previous_week.total AS previous_count,
        ROUND(
            ((current_week.total - previous_week.total) * 100.0 / NULLIF(previous_week.total, 0)), 
            0
        ) AS percentage_trend
    FROM 
        (SELECT COUNT(*) AS total 
         FROM user_emotions 
         WHERE user_id = ? 
         AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)) AS current_week
    CROSS JOIN 
        (SELECT COUNT(*) AS total 
         FROM user_emotions 
         WHERE user_id = ? 
         AND created_at >= DATE_SUB(NOW(), INTERVAL 14 DAY) 
         AND created_at < DATE_SUB(NOW(), INTERVAL 7 DAY)) AS previous_week;
  `;

  // Passing user_id twice for the two '?' placeholders
  db.query(sql, [user_id, user_id], (err, results) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({ 
        message: 'Database error', 
        status: 500, 
        result: null,
        description: err.message 
      });
    }

    const data = results[0];
    const trendValue = (data && data.percentage_trend !== null) ? data.percentage_trend : 0;

    res.status(200).json({
      message: 'Overall weekly trend calculated successfully',
      status: 200,
      result: {
        trend_percentage: trendValue,
        current_count: data.current_count || 0,
        previous_count: data.previous_count || 0,
        status_text: trendValue >= 0 ? "Better" : "Needs Attention" 
      }
    });
  });
};

exports.getWeeklyMoodGraphWithEmotion = (req, res) => {
  const { user_id } = req.params;

  if (!user_id) {
    return res.status(400).json({
      message: 'user_id is required',
      status: 400,
      result: null
    });
  }

  const sql = `
    SELECT 
      DATE(ue.created_at) AS date,
      e.emotion AS emotion,
      COUNT(ue.id) AS total
    FROM user_emotions ue
    INNER JOIN emotions e 
      ON ue.emotion_id = e.id
    WHERE ue.user_id = ?
      AND ue.created_at >= DATE_SUB(CURDATE(), INTERVAL 6 DAY)
    GROUP BY DATE(ue.created_at), e.emotion
    ORDER BY DATE(ue.created_at) ASC;
  `;

  db.query(sql, [user_id], (err, results) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({
        message: 'Database error',
        status: 500,
        result: null
      });
    }

    res.status(200).json({
      message: 'Weekly mood graph with emotion names',
      status: 200,
      result: results
    });
  });
};



exports.addUserEmotion = (req, res) => {
  const { user_id, emotion_id } = req.body; 

  if (!user_id || !emotion_id) {
    return res.status(400).json({
      message: 'user_id and emotion_id are required',
      status: 400,
      result: null,
      description: 'Please provide both user_id and emotion_id'
    });
  }

  const createdAt = new Date();
  const insertSql = 'INSERT INTO user_emotions (user_id, emotion_id, created_at) VALUES (?, ?, ?)';
  
  db.query(insertSql, [user_id, emotion_id, createdAt], (err, insertResult) => {
    if (err) {
      console.error('DB Error:', err);
      return res.status(500).json({
        message: 'Database error while inserting user emotion',
        status: 500,
        result: null,
        description: err.message
      });
    }

    res.status(201).json({
      message: 'User emotion added successfully',
      status: 201,
      result: {
        user_id,
        emotion_id,
        created_at: createdAt
      },
      description: `Emotion ID ${emotion_id} logged for user ${user_id}`
    });
  });
};




