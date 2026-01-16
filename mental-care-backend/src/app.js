const express = require('express');
const cors = require('cors');

const mentalRoutes = require('./routes/mental.routes');
const authRoutes = require('./routes/auth.routes');

const app = express();

app.use(cors());

// ✅ Use built-in JSON parser
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get('/', (req, res) => {
  res.json({ message: 'Mental Care Backend API running' });
});

app.use('/api/mental-care', mentalRoutes);
app.use('/api/auth', authRoutes);

module.exports = app;
