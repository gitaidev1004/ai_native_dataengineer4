"""CSV를 Parquet로 변환하고 크기를 비교한다"""
import os
import pandas as pd

src = 'data/orders.csv'
dst = 'data/orders.parquet'

df = pd.read_csv(src)
df.to_parquet(dst, engine='pyarrow', compression='snappy', index=False)

csv_mb = os.path.getsize(src) / 1024 / 1024
pq_mb  = os.path.getsize(dst) / 1024 / 1024

print(f"CSV     : {csv_mb:8.2f} MB")
print(f"Parquet : {pq_mb:8.2f} MB  ({pq_mb/csv_mb*100:.1f}%)")

# 필요한 컬럼만 읽을 수 있다
small = pd.read_parquet(dst, columns=['ordered_at', 'amount'])
print(f"두 컬럼만 읽기: {len(small):,}행 × {small.shape[1]}열")
