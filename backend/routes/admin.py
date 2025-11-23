from flask import Blueprint, request, jsonify
import mysql.connector
from config import Config
import jwt
import datetime
try:
    from .auth import users_col
except ImportError:
    print("Warning: Could not import 'users_col' from auth.py. Dashboard user count will be 0.")
    users_col = None 

admin_bp = Blueprint('admin', __name__)

def get_db_connection():
    return mysql.connector.connect(
        host=Config.MYSQL_HOST,
        user=Config.MYSQL_USER,
        password=Config.MYSQL_PASSWORD,
        database=Config.MYSQL_DATABASE
    )

def admin_required(f):
    def wrapper(*args, **kwargs):
        token = request.headers.get('Authorization')
        if not token or not token.startswith('Bearer '):
            return jsonify({'error': 'Unauthorized'}), 401
        token = token.split(' ')[1]
        try:
            decoded = jwt.decode(token, Config.JWT_SECRET, algorithms=['HS256'])
            if decoded.get('role') not in ['admin', 'super_admin']:
                return jsonify({'error': 'Insufficient privileges'}), 403
            request.admin_user = decoded.get('username')
        except Exception:
            return jsonify({'error': 'Invalid or expired token'}), 401
        return f(*args, **kwargs)
    wrapper.__name__ = f.__name__
    return wrapper

# -----------------------------------------------
# --- COUNTRY MANAGEMENT (Unchanged) ---
# -----------------------------------------------
@admin_bp.route('/countries', methods=['GET'])
@admin_required
def get_countries():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('get_all_countries')
        data = []
        for result in cursor.stored_results():
            data = result.fetchall()
        return jsonify(data), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/countries', methods=['POST'])
@admin_required
def add_country_route():
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Insert country directly to avoid relying on a stored procedure signature mismatch.
        # If caller provided country_id, include it; otherwise let DB auto-increment.
        cid = data.get('country_id')
        if cid is None or cid == '' or str(cid).lower() == 'null':
            cursor.execute(
                "INSERT INTO country (name, iso_code, region) VALUES (%s, %s, %s)",
                (data['name'], data['isoCode'], data['region'])
            )
        else:
            cursor.execute(
                "INSERT INTO country (country_id, name, iso_code, region) VALUES (%s, %s, %s, %s)",
                (int(cid), data['name'], data['isoCode'], data['region'])
            )
        conn.commit()
        return jsonify({'message': 'Country added successfully'}), 201
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/countries/<int:country_id>', methods=['PUT'])
@admin_required
def update_country_route(country_id):
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Call stored procedure which expects (p_country_id, p_name, p_iso_code, p_region)
        cursor.callproc('update_country', [country_id, data['name'], data['isoCode'], data['region']])
        conn.commit()
        return jsonify({'message': 'Country updated successfully'}), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/countries/<int:country_id>', methods=['DELETE'])
@admin_required
def delete_country_route(country_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc('delete_country', [country_id])
        conn.commit()
        return jsonify({'message': 'Country deleted successfully'}), 200
    except mysql.connector.Error as e:
        if e.sqlstate == '45000': return jsonify({'error': e.msg}), 409 
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# -----------------------------------------------
# --- PRODUCT MANAGEMENT (FIXED) ---
# -----------------------------------------------
@admin_bp.route('/products', methods=['GET'])
@admin_required
def get_products():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('get_all_products')
        data = []
        for result in cursor.stored_results():
            data = result.fetchall()
        return jsonify(data), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/products', methods=['POST'])
@admin_required
def add_product_route():
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Calls the new 'add_product' procedure
        cursor.callproc('add_product', [
            data['hsCode'], data['name'], data['category'], data['hsLevel'], data['unitMeasure']
        ])
        conn.commit()
        return jsonify({'message': 'Product added successfully'}), 201
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# --- THIS ROUTE IS NOW <string:hs_code> ---
@admin_bp.route('/products/<string:hs_code>', methods=['PUT'])
@admin_required
def update_product_route(hs_code):
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Calls the new 'update_product' procedure
        cursor.callproc('update_product', [
            hs_code, data['name'], data['category'], data['hsLevel'], data['unitMeasure']
        ])
        conn.commit()
        return jsonify({'message': 'Product updated successfully'}), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# --- THIS ROUTE IS NOW <string:hs_code> ---
@admin_bp.route('/products/<string:hs_code>', methods=['DELETE'])
@admin_required
def delete_product_route(hs_code):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Calls the new 'delete_product' procedure
        cursor.callproc('delete_product', [hs_code])
        conn.commit()
        return jsonify({'message': 'Product deleted successfully'}), 200
    except mysql.connector.Error as e:
        if e.sqlstate == '45000': return jsonify({'error': e.msg}), 409
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# -----------------------------------------------
# --- TARIFF MANAGEMENT (FIXED) ---
# -----------------------------------------------
# --- ADD THIS NEW, BETTER ROUTE ---
@admin_bp.route('/lookups', methods=['GET'])
@admin_required
def get_admin_lookups():
    conn = get_db_connection()
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.callproc('get_admin_lookups') # Calls the new 4-result procedure
        
        results = []
        for result in cursor.stored_results():
            results.append(result.fetchall())
            
        countries = results[0]
        products = results[1]
        agreements = results[2]
        years = [r['year'] for r in results[3]] # Convert year dicts to a list
        
        cursor.close()
        return jsonify({
            'countries': countries, 
            'products': products, 
            'agreements': agreements,
            'years': years
        }), 200
        
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        conn.close()

@admin_bp.route('/tariffs', methods=['GET'])
@admin_required
def get_tariffs():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('get_all_tariffs')
        data = []
        for result in cursor.stored_results():
            data = result.fetchall()
        return jsonify(data), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/tariffs', methods=['POST'])
@admin_required
def add_tariff_route():
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # 'productId' from frontend is now hs_code (string)
        cursor.callproc('add_tariff', [
            data['countryId'], data['productId'], data['rate'],
            data['type'], data['year'], data['currency'], data.get('agreementId', '')
        ])
        conn.commit()
        return jsonify({'message': 'Tariff added successfully'}), 201
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/tariffs/<int:tariff_id>', methods=['PUT'])
@admin_required
def update_tariff_route(tariff_id):
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # 'productId' from frontend is now hs_code (string)
        cursor.callproc('update_tariff', [
            tariff_id, data['countryId'], data['productId'], data['rate'],
            data['type'], data['year'], data['currency'], data.get('agreementId', '')
        ])
        conn.commit()
        return jsonify({'message': 'Tariff updated successfully'}), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/tariffs/<int:tariff_id>', methods=['DELETE'])
@admin_required
def delete_tariff_route(tariff_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.callproc('delete_tariff', [tariff_id])
        conn.commit()
        return jsonify({'message': 'Tariff deleted successfully'}), 200
    except mysql.connector.Error as e:
        if e.sqlstate == '45000': return jsonify({'error': e.msg}), 409
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# -----------------------------------------------
# --- TRADE FLOW MANAGEMENT (FIXED) ---
# -----------------------------------------------
@admin_bp.route('/trade-flows', methods=['GET'])
@admin_required
def get_trade_flows():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.callproc('get_all_trade_flows')
        data = []
        for result in cursor.stored_results():
            data = result.fetchall()
        return jsonify(data), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/trade-flows', methods=['POST'])
@admin_required
def add_trade_flow_route():
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # 'productId' from frontend is now hs_code (string)
        cursor.callproc('add_trade_flow', [
            data['type'], data['exportingCountryId'], data['importingCountryId'],
            data['productId'], data['valueUSD'], data['quantity'], data['year']
        ])
        conn.commit()
        return jsonify({'message': 'Trade flow added successfully'}), 201
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/trade-flows/<int:trade_flow_id>', methods=['PUT'])
@admin_required
def update_trade_flow_route(trade_flow_id):
    data = request.json
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # 'productId' from frontend is now hs_code (string)
        cursor.callproc('update_trade_flow', [
            trade_flow_id, data['type'], data['exportingCountryId'], data['importingCountryId'],
            data['productId'], data['valueUSD'], data['quantity'], data['year']
        ])
        conn.commit()
        return jsonify({'message': 'Trade flow updated successfully'}), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# --- THIS ROUTE IS NOW <int:trade_flow_id> ---
@admin_bp.route('/trade-flows/<int:trade_flow_id>', methods=['DELETE'])
@admin_required
def delete_trade_flow_route(trade_flow_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        # Use 'flow_id' which is 'p_trade_flow_id'
        cursor.callproc('delete_trade_flow', [trade_flow_id])
        conn.commit()
        return jsonify({'message': 'Trade flow deleted successfully'}), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

# -----------------------------------------------
# --- AUDIT LOGS & DASHBOARD (FIXED) ---
# -----------------------------------------------
@admin_bp.route('/audit-logs', methods=['GET'])
@admin_required
def get_audit_logs_route():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    try:
        # This procedure was correct
        cursor.callproc('get_audit_logs')
        data = []
        for result in cursor.stored_results():
            data = result.fetchall()
        
        for row in data:
            if 'timestamp' in row and row['timestamp']:
                row['timestamp'] = row['timestamp'].isoformat()
                
        return jsonify(data), 200
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        cursor.close()
        conn.close()

@admin_bp.route('/dashboard-kpis', methods=['GET'])
@admin_required
def get_dashboard_kpis_route():
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        # This procedure was correct
        cursor.callproc('get_dashboard_kpis')
        mysql_kpis = {}
        for result in cursor.stored_results():
            mysql_kpis = result.fetchone()
        cursor.close()
        conn.close()

        active_users = 0
        if users_col:
            active_users = users_col.count_documents({})
        else:
            print("Error: users_col is not initialized. Cannot count users.")

        kpis = {
            'totalCountries': mysql_kpis.get('totalCountries', 0),
            'totalTradeRecords': mysql_kpis.get('totalTradeRecords', 0),
            'activeUsers': active_users,
            'systemHealth': '99.9%'
        }
        
        return jsonify(kpis), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500