from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook
import pandas as pd
import logging

# DAG paraméterek
default_args = {
    'owner': 'data_engineering_team',
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
    'start_date': datetime(2026, 6, 13),
}

dag = DAG(
    'demo_etl_pipeline',
    default_args=default_args,
    description='IIR Project - Demo ETL Pipeline',
    schedule_interval='@daily',
    catchup=False,
    tags=['iir', 'etl', 'demo'],
)

# Python task: Adatok ellenőrzése
def check_data_quality(**context):
    """Adatminőség ellenőrzés"""
    logging.info("=== DATA QUALITY CHECK ===")
    
    hook = PostgresHook(postgres_conn_id='postgres_default')
    
    # Lekérdezés az adatbázisból
    sql = """
    SELECT 
        COUNT(*) as total_records,
        COUNT(DISTINCT region) as num_regions,
        COUNT(DISTINCT category) as num_categories
    FROM iir_data.raw_sales;
    """
    
    result = hook.get_first(sql)
    
    if result:
        logging.info(f"Total Records: {result[0]}")
        logging.info(f"Regions: {result[1]}")
        logging.info(f"Categories: {result[2]}")
    else:
        logging.warning("No data found!")
    
    return result

# Python task: Adatok feldolgozása
def process_sales_data(**context):
    """Napi szintű adatok feldolgozása"""
    logging.info("=== PROCESSING SALES DATA ===")
    
    hook = PostgresHook(postgres_conn_id='postgres_default')
    
    # Adatok betöltése
    sql = "SELECT * FROM iir_data.raw_sales ORDER BY transaction_date DESC LIMIT 100"
    df = pd.read_sql(sql, hook.get_conn())
    
    logging.info(f"Loaded {len(df)} records")
    logging.info(f"Columns: {df.columns.tolist()}")
    
    # Feldolgozás: napi összegzés
    if not df.empty:
        daily_summary = df.groupby(df['transaction_date'].dt.date).agg({
            'total_amount': 'sum',
            'quantity': 'sum',
            'id': 'count'
        }).reset_index()
        
        daily_summary.columns = ['date', 'total_sales', 'total_quantity', 'num_transactions']
        logging.info(f"\nDaily Summary:\n{daily_summary.to_string()}")
    
    return f"Processed {len(df)} records"

# Python task: Adatok betöltése az aggregált táblába
def load_aggregated_data(**context):
    """Feldolgozott adatok betöltése"""
    logging.info("=== LOADING AGGREGATED DATA ===")
    
    hook = PostgresHook(postgres_conn_id='postgres_default')
    
    # SQL: Napi összegzés az aggregált táblába
    load_sql = """
    INSERT INTO iir_data.daily_summary (date, total_sales, total_quantity, num_transactions, avg_transaction_value)
    SELECT
        DATE(transaction_date) as date,
        SUM(total_amount) as total_sales,
        SUM(quantity) as total_quantity,
        COUNT(*) as num_transactions,
        AVG(total_amount) as avg_transaction_value
    FROM iir_data.raw_sales
    WHERE DATE(transaction_date) = CURRENT_DATE
    GROUP BY DATE(transaction_date)
    ON CONFLICT (date) DO UPDATE SET
        total_sales = EXCLUDED.total_sales,
        total_quantity = EXCLUDED.total_quantity,
        num_transactions = EXCLUDED.num_transactions,
        avg_transaction_value = EXCLUDED.avg_transaction_value;
    """
    
    hook.run(load_sql)
    logging.info("Data loaded successfully")

# Python task: ETL Log naplózás
def log_etl_execution(**context):
    """ETL végrehajtás naplózása"""
    logging.info("=== ETL EXECUTION LOGGING ===")
    
    hook = PostgresHook(postgres_conn_id='postgres_default')
    
    execution_date = context['execution_date']
    
    log_sql = f"""
    INSERT INTO iir_data.etl_log (job_name, status, records_processed, start_time, end_time, duration_seconds)
    SELECT
        'demo_etl_pipeline',
        'SUCCESS',
        COUNT(*) as records,
        MIN(created_at) as start_time,
        MAX(created_at) as end_time,
        EXTRACT(EPOCH FROM (MAX(created_at) - MIN(created_at)))::INTEGER as duration
    FROM iir_data.raw_sales
    WHERE DATE(transaction_date) = '{execution_date.date()}';
    """
    
    hook.run(log_sql)
    logging.info("ETL execution logged")

# Task 1: Data Quality Check
check_quality = PythonOperator(
    task_id='check_data_quality',
    python_callable=check_data_quality,
    dag=dag,
)

# Task 2: Process Sales Data
process_data = PythonOperator(
    task_id='process_sales_data',
    python_callable=process_sales_data,
    dag=dag,
)

# Task 3: Load Aggregated Data
load_data = PythonOperator(
    task_id='load_aggregated_data',
    python_callable=load_aggregated_data,
    dag=dag,
)

# Task 4: Log ETL Execution
log_execution = PythonOperator(
    task_id='log_etl_execution',
    python_callable=log_etl_execution,
    dag=dag,
)

# Task 5: Generate Report (Bash)
generate_report = BashOperator(
    task_id='generate_report',
    bash_command='echo "ETL Pipeline completed successfully!" && date',
    dag=dag,
)

# DAG függőségek (Task flow)
check_quality >> process_data >> load_data >> log_execution >> generate_report
