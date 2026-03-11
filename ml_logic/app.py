from flask import Flask, request, jsonify
from flask_cors import CORS
from predict import get_farmer_advice 

app = Flask(__name__)
CORS(app) 

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.json
        commodity = data.get('commodity')
        market = data.get('market')
        last_price = float(data.get('last_price', 0))
        month = int(data.get('month', 1))
        day = int(data.get('day', 1))

        # Prediction logic
        result = get_farmer_advice(commodity, market, last_price, month, day)
        
        # 🔥 FIX: Agar result string hai (Error message), toh use JSON mein convert karo
        if isinstance(result, str):
            return jsonify({
                "predicted": 0.0,
                "advice": result  # Yahan woh "Not enough data" wala message jayega
            })
        
        # Agar result pehle se dictionary hai, toh waise hi bhej do
        return jsonify(result)

    except Exception as e:
        return jsonify({
            "predicted": 0.0,
            "advice": f"Error: {str(e)}"
        }), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True, threaded=False)