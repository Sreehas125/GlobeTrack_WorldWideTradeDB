from flask import Blueprint, request, jsonify
from pymongo import MongoClient
import bcrypt
import jwt
import datetime
from config import Config

auth_bp = Blueprint('auth', __name__)

# --- SUGGESTION: Move these lines to the top level ---
# By defining these here (outside a function), 
# 'users_col' can be imported by admin.py
mongo_client = MongoClient(Config.MONGODB_URI)
db = mongo_client[Config.MONGODB_DATABASE]
users_col = db['users']
admins_col = db['admins']
# --- END SUGGESTION ---

@auth_bp.route('/register', methods=['POST'])
def register_user():
    data = request.json
    required = ['fullname', 'email', 'password']
    if not all(field in data for field in required):
        return jsonify({'error': 'Missing fields'}), 400

    if users_col.find_one({'email': data['email'].lower()}):
        return jsonify({'error': 'Email already exists'}), 409

    hashed_pw = bcrypt.hashpw(data['password'].encode(), bcrypt.gensalt())
    users_col.insert_one({
        'fullname': data['fullname'],
        'email': data['email'].lower(),
        'password': hashed_pw,
        'created_at': datetime.datetime.utcnow()
    })
    return jsonify({'message': 'Signup successful!'}), 201

@auth_bp.route('/login', methods=['POST'])
def login_user():
    data = request.json
    user = users_col.find_one({'email': data.get('email', '').lower()})
    if not user or not bcrypt.checkpw(data['password'].encode(), user['password']):
        return jsonify({'error': 'Invalid credentials'}), 401

    token = jwt.encode({
        'user_id': str(user['_id']),
        'exp': datetime.datetime.utcnow() + datetime.timedelta(hours=Config.JWT_EXPIRATION_HOURS)
    }, Config.JWT_SECRET, algorithm='HS256')

    return jsonify({
        'token': token,
        'user': {
            'fullname': user['fullname'],
            'email': user['email']
        }
    })

@auth_bp.route('/admin/login', methods=['POST'])
def login_admin():
    data = request.json or {}

    # Accept either a username or an email in the login field.
    identifier = data.get('username') or data.get('email') or data.get('identifier')
    password = data.get('password')

    if not identifier or not password:
        return jsonify({'error': 'Missing credentials'}), 400

    # Try lookup by username first, then by email (case-insensitive)
    admin = admins_col.find_one({'username': identifier})
    if not admin and '@' in identifier:
        admin = admins_col.find_one({'email': identifier.lower()})

    if not admin or not bcrypt.checkpw(password.encode(), admin['password']):
        return jsonify({'error': 'Invalid admin credentials'}), 401

    token = jwt.encode({
        'username': admin['username'],
        'role': admin.get('role'),
        'exp': datetime.datetime.utcnow() + datetime.timedelta(hours=Config.JWT_EXPIRATION_HOURS)
    }, Config.JWT_SECRET, algorithm='HS256')

    return jsonify({
        'token': token,
        'admin': {
            'username': admin['username'],
            'email': admin.get('email'),
            'role': admin.get('role')
        }
    })