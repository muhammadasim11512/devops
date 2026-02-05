const request = require('supertest');
const app = require('./server');

describe('Backend API', () => {
  test('GET /api/health should return health status', async () => {
    const response = await request(app)
      .get('/api/health')
      .expect(200);
    
    expect(response.body.status).toBe('healthy');
    expect(response.body.timestamp).toBeDefined();
  }, 10000);

  test('POST /api/login with valid credentials', async () => {
    const response = await request(app)
      .post('/api/login')
      .send({ username: 'admin', password: 'password123' })
      .expect(200);
    
    expect(response.body.success).toBe(true);
    expect(response.body.user).toBe('admin');
  }, 10000);

  test('POST /api/login with invalid credentials', async () => {
    const response = await request(app)
      .post('/api/login')
      .send({ username: 'wrong', password: 'wrong' })
      .expect(401);
    
    expect(response.body.success).toBe(false);
  });
});