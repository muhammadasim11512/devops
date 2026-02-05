#!/bin/bash

echo "=== DevOps Assignment Test Script ==="

# Test backend health
echo "Testing backend health endpoint..."
curl -s http://localhost:5000/api/health | jq .

# Test login endpoint
echo "Testing login endpoint..."
curl -s -X POST http://localhost:5000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"password123"}' | jq .

# Test invalid login
echo "Testing invalid login..."
curl -s -X POST http://localhost:5000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"wrong","password":"wrong"}' | jq .

echo "=== Test Complete ==="