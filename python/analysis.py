import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv('data/retail_clean_v2.csv')
print(df.shape)
print(df.head())
print(df.dtypes)

print(df['price'].apply(type).value_counts())
print(df[df['price'].apply(lambda x: not isinstance(x, (int, float)))]['price'].unique()[:20])

df['price'] = pd.to_numeric(df['price'], errors='coerce')
print(df['price'].dtype)
print(df['price'].isna().sum())

df['invoice_date'] = pd.to_datetime(df['invoice_date'], errors='coerce')
print(df['invoice_date'].dtype)
print(df['invoice_date'].isna().sum())
print(df['invoice_date'].min(), df['invoice_date'].max())

df = df.dropna(subset=['price', 'invoice_date'])
print(df.shape)

df['revenue'] = df['quantity'] * df['price']
monthly = df[df['quantity'] > 0].groupby(df['invoice_date'].dt.to_period('M'))['revenue'].sum()

plt.figure(figsize=(12, 6))
monthly.plot(kind='line', marker='o')
plt.title('Monthly Revenue Trend (Dec 2009 - Dec 2011)')
plt.xlabel('Month')
plt.ylabel('Revenue (£)')
plt.grid(True, alpha=0.3)
plt.tight_layout()
plt.savefig('dashboards/monthly_revenue_trend.png', dpi=150)
plt.show()

country_stats = df.groupby('country').agg(
    total_transactions=('invoice', 'count'),
    cancelled=('quantity', lambda x: (x < 0).sum())
)
country_stats['cancellation_rate'] = country_stats['cancelled'] / country_stats['total_transactions'] * 100
country_stats = country_stats[country_stats['total_transactions'] >= 500].sort_values('cancellation_rate', ascending=True)

plt.figure(figsize=(10, 8))
plt.barh(country_stats.index, country_stats['cancellation_rate'], color='#4472C4')
plt.title('Cancellation Rate by Country (min. 500 transactions)')
plt.xlabel('Cancellation Rate (%)')
plt.tight_layout()
plt.savefig('dashboards/cancellation_rate_by_country.png', dpi=150)
plt.show()