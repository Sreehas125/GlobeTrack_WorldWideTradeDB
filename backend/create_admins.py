import bcrypt
from pymongo import MongoClient
import datetime

MONGODB_URI = "mongodb://localhost:27017/"
MONGODB_DATABASE = "trade_admin"

def create_admins():
    mongo_client = MongoClient(MONGODB_URI)
    db = mongo_client[MONGODB_DATABASE]
    admins_col = db['admins']

    admins = [
        {
            "username": "admin1",
            "password": bcrypt.hashpw("admin123".encode(), bcrypt.gensalt()),
            "email": "admin1@trade.com",
            "role": "super_admin",
            "created_at": datetime.datetime.utcnow()
        },
        {
            "username": "admin2",
            "password": bcrypt.hashpw("admin123".encode(), bcrypt.gensalt()),
            "email": "admin2@trade.com",
            "role": "admin",
            "created_at": datetime.datetime.utcnow()
        },
    ]

    for admin in admins:
        if admins_col.find_one({"username": admin["username"]}):
            print(f"Admin {admin['username']} already exists. Skipping.")
        else:
            admins_col.insert_one(admin)
            print(f"Admin {admin['username']} created.")

if __name__ == '__main__':
    create_admins()
