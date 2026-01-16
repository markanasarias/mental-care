const db = require('../config/db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

exports.register = async (req, res) => {
  const { name, email, password } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({
      success: false,
      message: 'All fields are required',
    });
  }

  try {
    db.query(
      'SELECT id FROM users WHERE email = ?',
      [email],
      async (err, result) => {
        if (result.length > 0) {
          return res.status(409).json({
            success: false,
            message: 'Email already exists',
          });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Insert user
        db.query(
          'INSERT INTO users (name, email, password) VALUES (?, ?, ?)',
          [name, email, hashedPassword],
          (err) => {
            if (err) {
              console.error(err);
              return res.status(500).json({
                success: false,
                message: 'Registration failed',
              });
            }

            res.json({
              success: true,
              message: 'User registered successfully',
            });
          }
        );
      }
    );
  } catch (error) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
};

exports.login = async (req, res) => {
  try {
    const { email } = req.body || {};

    if (!email) {
      return res.status(400).json({
        message: 'Email is required',
        status: 400,
        result: null,
        description: 'Please provide an email to login',
      });
    }

    // Check if user exists
    db.query(
      'SELECT id, email FROM users WHERE email = ?',
      [email],
      (err, results) => {
        if (err) {
          console.error(err);
          return res.status(500).json({
            message: 'Database error',
            status: 500,
            result: null,
            description: 'Failed to query the database',
          });
        }

        if (results.length > 0) {
          // User exists, generate JWT
          const user = results[0];
          const token = jwt.sign(
            { id: user.id, email: user.email },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
          );

          return res.status(200).json({
            message: 'Login successful',
            status: 200,
            result: { token, user },
            description: 'User logged in successfully',
          });
        } else {
          // User does not exist, insert into DB
          const insertQuery = 'INSERT INTO users (email, created_at) VALUES (?, NOW())';
          db.query(insertQuery, [email], (insertErr, insertResult) => {
            if (insertErr) {
              console.error(insertErr);
              return res.status(500).json({
                message: 'Database error on insert',
                status: 500,
                result: null,
                description: 'Failed to insert new user into database',
              });
            }

            const newUser = {
              id: insertResult.insertId,
              email,
            };

            // Generate JWT for new user
            const token = jwt.sign(
              { id: newUser.id, email: newUser.email },
              process.env.JWT_SECRET,
              { expiresIn: '7d' }
            );

            res.status(201).json({
              message: 'Login successful',
              status: 201,
              result: { token, user: newUser },
              description: 'New user created and logged in successfully',
            });
          });
        }
      }
    );
  } catch (error) {
    res.status(500).json({
      message: 'Internal server error',
      status: 500,
      result: null,
      description: error.message,
    });
  }
};

