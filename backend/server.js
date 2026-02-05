const express = require('express');
const cors = require('cors');
const redis = require('redis');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Redis client
let redisClient;
(async () => {
  try {
    redisClient = redis.createClient({
      host: process.env.REDIS_HOST || 'redis',
      port: process.env.REDIS_PORT || 6379,
      socket: {
        connectTimeout: 5000,
        lazyConnect: true
      }
    });
    
    redisClient.on('error', (err) => {
      console.log('Redis error:', err.message);
    });
    
    if (process.env.NODE_ENV !== 'test') {
      await redisClient.connect();
      console.log('Connected to Redis');
    }
  } catch (error) {
    console.log('Redis connection failed:', error.message);
  }
})();

// Health endpoint
app.get('/api/health', async (req, res) => {
  let redisStatus = 'disconnected';
  try {
    if (redisClient && redisClient.isOpen) {
      await redisClient.ping();
      redisStatus = 'connected';
    }
  } catch (error) {
    redisStatus = 'error';
  }
  
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    redis: redisStatus
  });
});

// Login endpoint
app.post('/api/login', async (req, res) => {
  const { username, password } = req.body;
  
  // Simple credential check
  if (username === 'admin' && password === 'password123') {
    try {
      // Store session in Redis
      if (redisClient && redisClient.isOpen) {
        await redisClient.setEx(`session:${username}`, 3600, JSON.stringify({
          username,
          loginTime: new Date().toISOString()
        }));
      }
    } catch (error) {
      console.log('Redis error:', error.message);
    }
    
    res.json({ 
      success: true, 
      message: 'Login successful',
      user: username 
    });
  } else {
    res.status(401).json({ 
      success: false, 
      message: 'Invalid credentials' 
    });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Backend server running on port ${PORT}`);
});

module.exports = app;