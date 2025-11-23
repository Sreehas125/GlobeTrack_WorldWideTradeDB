# Create this file: app.py

from flask import Flask
from flask_cors import CORS # Import Flask-CORS
from config import Config

# Import your blueprints
from routes.auth import auth_bp
from routes.trade import trade_bp
from routes.admin import admin_bp

app = Flask(__name__)
app.config.from_object(Config)

# --- THIS IS THE CRITICAL PART ---
# Configure CORS
CORS(app, resources={
    r"/*": {
        "origins": ["http://localhost:8080"],
        "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization"]
    }
})

# Register all your blueprints
app.register_blueprint(auth_bp)
app.register_blueprint(trade_bp, url_prefix='/trade')
app.register_blueprint(admin_bp, url_prefix='/admin')

if __name__ == '__main__':
    # Run the app on port 5000
    app.run(debug=True, port=5000)