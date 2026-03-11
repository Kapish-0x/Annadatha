import pandas as pd
import xgboost as xgb
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
import pickle
import os

# Paths
base_path = os.path.dirname(os.path.abspath(__file__))
data_path = os.path.join(base_path, 'data', 'cleaned_data.csv')

def train():
    df = pd.read_csv(data_path)

    # 1. Encoding: Text ko numbers mein badlo (App identification ke liye)
    le_commodity = LabelEncoder()
    le_market = LabelEncoder()
    
    df['commodity_enc'] = le_commodity.fit_transform(df['commodity'])
    df['market_enc'] = le_market.fit_transform(df['market'])

    # 2. Features and Target
    # Hum 'lag_1', 'month', etc. use karke 'modal_price' predict karenge
    features = ['commodity_enc', 'market_enc', 'month', 'day_of_week', 'lag_1', 'lag_7']
    X = df[features]
    y = df['modal_price']

    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    # 3. XGBoost Model Training
    print("🚀 Training the Annadatha Price Engine...")
    model = xgb.XGBRegressor(n_estimators=100, learning_rate=0.1, max_depth=5)
    model.fit(X_train, y_train)

    # 4. Save everything for the App's Backend
    with open(os.path.join(base_path, 'price_model.pkl'), 'wb') as f:
        pickle.dump(model, f)
    
    # Encoders save karna zaroori hai taaki app "Paddy" ko sahi number de sake
    with open(os.path.join(base_path, 'encoders.pkl'), 'wb') as f:
        pickle.dump({'commodity': le_commodity, 'market': le_market}, f)

    print("✅ Model & Encoders saved as .pkl files!")
    print(f"📈 Model Accuracy (R2 Score): {model.score(X_test, y_test):.2f}")

if __name__ == "__main__":
    train()