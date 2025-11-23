from flask import Blueprint, request, jsonify
import mysql.connector
from config import Config

trade_bp = Blueprint('trade', __name__)

def get_db_connection():
    return mysql.connector.connect(
        host=Config.MYSQL_HOST,
        user=Config.MYSQL_USER,
        password=Config.MYSQL_PASSWORD,
        database=Config.MYSQL_DATABASE
    )

# In trade.py

@trade_bp.route('/summary', methods=['POST'])
def tariff_summary():
    try:
        params = request.json
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        
        # Convert 'null' strings to None
        exporter_id = None if params.get('exporter_id') == 'null' else params.get('exporter_id')
        importer_id = None if params.get('importer_id') == 'null' else params.get('importer_id')
        hs_code = None if params.get('hs_code') == 'null' else params.get('hs_code')
        year = None if params.get('year') == 'null' else params.get('year')
        
        cursor.callproc('get_tariff_summary', [
            exporter_id,
            importer_id,
            hs_code,
            year
        ])
        
        for result in cursor.stored_results():
            data = result.fetchone()
        
        if data is None:
            data = {
                'total_trade_value': 0,
                'export_rate': 0,
                'import_rate': 0,
                'avg_tariff_rate': 0
            }
            
        cursor.close()
        conn.close()
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@trade_bp.route('/top-trades', methods=['GET'])
def top_trades():
    try:
        # Get parameters from query string
        exporter_id = request.args.get('exporter_id')
        importer_id = request.args.get('importer_id')
        product_id = request.args.get('product_id')
        year = request.args.get('year')
        
        # Convert 'null' strings to None
        exporter_id = None if exporter_id == 'null' else exporter_id
        importer_id = None if importer_id == 'null' else importer_id
        product_id = None if product_id == 'null' else product_id
        year = None if year == 'null' else year
        
        # Determine limit based on filter combination
        limit = 15  # default
        if exporter_id and importer_id:
            limit = 10
        elif exporter_id or importer_id:
            limit = 15
        elif product_id:
            limit = 20
        
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        
        cursor.callproc('get_top_trades', [
            exporter_id,
            importer_id,
            product_id,
            year,
            limit
        ])
        
        for result in cursor.stored_results():
            data = result.fetchall()
            
        if not data:
            data = []
            
        cursor.close()
        conn.close()
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500


# In trade.py (at the end of the file)

@trade_bp.route('/lookups', methods=['GET'])
def get_public_lookups():
    conn = get_db_connection()
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.callproc('get_public_lookups')
        
        results = []
        for result in cursor.stored_results():
            results.append(result.fetchall())
        
        countries = results[0]
        products = results[1]
        years = [r['year'] for r in results[2]] # Convert list of dicts to simple list
        
        cursor.close()
        return jsonify({
            'countries': countries, 
            'products': products, 
            'years': years
        }), 200
        
    except mysql.connector.Error as e:
        return jsonify({'error': str(e)}), 500
    finally:
        conn.close()