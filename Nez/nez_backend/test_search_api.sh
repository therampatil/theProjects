#!/bin/bash

# Test search functionality
BASE_URL="http://localhost:8001"

echo "=== Testing Search Functionality ==="
echo ""

# Step 1: Login to get token
echo "1. Logging in to get authentication token..."
LOGIN_RESPONSE=$(curl -s -X POST "${BASE_URL}/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpass123"
  }')

TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
  echo "❌ Failed to get authentication token"
  echo "Response: $LOGIN_RESPONSE"
  exit 1
fi

echo "✅ Got authentication token"
echo ""

# Step 2: Test search with various queries
echo "2. Testing search with query 'AI'..."
SEARCH_RESPONSE=$(curl -s -X GET "${BASE_URL}/articles/search?q=AI&limit=5" \
  -H "Authorization: Bearer $TOKEN")

echo "Response:"
echo "$SEARCH_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$SEARCH_RESPONSE"
echo ""

# Step 3: Test empty query
echo "3. Testing search with empty query..."
EMPTY_RESPONSE=$(curl -s -X GET "${BASE_URL}/articles/search?q=" \
  -H "Authorization: Bearer $TOKEN")

echo "Response:"
echo "$EMPTY_RESPONSE"
echo ""

# Step 4: Test search with common term
echo "4. Testing search with query 'India'..."
INDIA_RESPONSE=$(curl -s -X GET "${BASE_URL}/articles/search?q=India&limit=3" \
  -H "Authorization: Bearer $TOKEN")

echo "Response:"
echo "$INDIA_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$INDIA_RESPONSE"
echo ""

echo "=== Search API Test Complete ==="

