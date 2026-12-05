#!/bin/bash

# YouTube Data API Configuration Script
# This script helps you set up the YouTube Data API integration

echo "=========================================="
echo "YouTube Data API Setup for Nez App"
echo "=========================================="
echo ""

# Check if API key is provided as argument
if [ -z "$1" ]; then
    echo "ERROR: No API key provided!"
    echo ""
    echo "Usage:"
    echo "  ./configure_youtube.sh YOUR_API_KEY"
    echo ""
    echo "How to get a YouTube API key:"
    echo "  1. Go to https://console.cloud.google.com/"
    echo "  2. Create a new project or select existing"
    echo "  3. Enable 'YouTube Data API v3'"
    echo "  4. Go to Credentials → Create Credentials → API Key"
    echo "  5. Copy the API key and run this script"
    echo ""
    exit 1
fi

API_KEY="$1"

echo "✓ API Key received: ${API_KEY:0:10}..."
echo ""

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file..."
    touch .env
fi

# Add or update API key in .env
if grep -q "YOUTUBE_API_KEY" .env; then
    echo "Updating existing API key in .env..."
    sed -i.bak "s/YOUTUBE_API_KEY=.*/YOUTUBE_API_KEY=$API_KEY/" .env
    rm .env.bak
else
    echo "Adding API key to .env..."
    echo "YOUTUBE_API_KEY=$API_KEY" >> .env
fi

echo "✓ API key saved to .env file"
echo ""

# Create VS Code launch configuration
VSCODE_DIR=".vscode"
LAUNCH_JSON="$VSCODE_DIR/launch.json"

if [ ! -d "$VSCODE_DIR" ]; then
    echo "Creating .vscode directory..."
    mkdir -p "$VSCODE_DIR"
fi

echo "Creating VS Code launch configuration..."
cat > "$LAUNCH_JSON" << EOF
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "nez_app",
      "request": "launch",
      "type": "dart",
      "args": [
        "--dart-define=YOUTUBE_API_KEY=$API_KEY"
      ]
    },
    {
      "name": "nez_app (profile mode)",
      "request": "launch",
      "type": "dart",
      "flutterMode": "profile",
      "args": [
        "--dart-define=YOUTUBE_API_KEY=$API_KEY"
      ]
    },
    {
      "name": "nez_app (release mode)",
      "request": "launch",
      "type": "dart",
      "flutterMode": "release",
      "args": [
        "--dart-define=YOUTUBE_API_KEY=$API_KEY"
      ]
    }
  ]
}
EOF

echo "✓ VS Code launch configuration created"
echo ""

# Add .env to .gitignore
if [ -f .gitignore ]; then
    if ! grep -q ".env" .gitignore; then
        echo "Adding .env to .gitignore..."
        echo "" >> .gitignore
        echo "# Environment variables" >> .gitignore
        echo ".env" >> .gitignore
        echo "✓ .env added to .gitignore"
    else
        echo "✓ .env already in .gitignore"
    fi
fi

echo ""
echo "=========================================="
echo "✓ Setup Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo ""
echo "1. Run the app in VS Code (F5) - API key will be automatically loaded"
echo ""
echo "2. Or run from command line:"
echo "   flutter run --dart-define=YOUTUBE_API_KEY=$API_KEY"
echo ""
echo "3. Test the integration:"
echo "   - Open lib/features/youtube/presentation/youtube_explore_screen.dart"
echo "   - Navigate to this screen in your app"
echo "   - Try searching for videos or viewing trending content"
echo ""
echo "4. Check the documentation:"
echo "   - lib/features/youtube/README.md"
echo "   - lib/features/youtube/youtube_integration_examples.dart"
echo ""
echo "⚠️  Important: Never commit your API key to version control!"
echo "    The .env file is now in .gitignore"
echo ""
