import pandas as pd
import os

# Base path setup
base_path = os.path.dirname(os.path.abspath(__file__))
# Note: Spelling matched with your screenshot 'telengana'
data_file = os.path.join(base_path, 'data', 'telengana_data.csv') 

def clean_and_feature_engineer():
    if not os.path.exists(data_file):
        print(f"❌ File nahi mili! Path check karo: {data_file}")
        return

    # 1. Load Data
    df = pd.read_csv(data_file)
    print("✅ Raw Data Loaded!")

    # 2. Cleanup columns
    df.columns = df.columns.str.strip().str.lower().str.replace(' ', '_')

    # 3. Filter Target Crops
    # Check your terminal output for exact names, common ones are below:
    target_crops = ['Paddy(Dhan)', 'Cotton', 'Maize']
    df = df[df['commodity'].isin(target_crops)]

    # 4. Convert Types
    df['modal_price'] = pd.to_numeric(df['modal_price'], errors='coerce')
    df['arrival_date'] = pd.to_datetime(df['arrival_date'], dayfirst=True, errors='coerce')
    df = df.dropna(subset=['modal_price', 'arrival_date'])

    # 5. FEATURE ENGINEERING (Brain for the Model)
    print("🧠 Creating features for prediction...")
    df = df.sort_values(by=['commodity', 'market', 'arrival_date'])
    
    # Lags: Aaj ka price predict karne ke liye kal ka price chahiye
    df['lag_1'] = df.groupby(['commodity', 'market'])['modal_price'].shift(1)
    df['lag_7'] = df.groupby(['commodity', 'market'])['modal_price'].shift(7)
    
    # Time features
    df['month'] = df['arrival_date'].dt.month
    df['day_of_week'] = df['arrival_date'].dt.dayofweek
    
    df = df.dropna() # Remove rows where lags are empty

    print(f"\n✅ Final Cleaned Rows: {len(df)}")
    
    # Save for training
    output_path = os.path.join(base_path, 'data', 'cleaned_data.csv')
    df.to_csv(output_path, index=False)
    print(f"📂 Saved cleaned data to: {output_path}")

if __name__ == "__main__":
    clean_and_feature_engineer()