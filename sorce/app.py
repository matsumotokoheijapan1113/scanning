import os
import json
import boto3
import psycopg2

def lambda_handler(event, context):
    try:
        # Secrets Manager から認証情報取得
        client = boto3.client("secretsmanager")
        secret_arn = os.environ["DB_SECRET_ARN"]

        response = client.get_secret_value(SecretId=secret_arn)
        secret = json.loads(response["SecretString"])

        db_user = secret["username"]
        db_password = secret["password"]

        # PostgreSQL 接続
        conn = psycopg2.connect(
            host=os.environ["DB_HOST"],
            port=os.environ["DB_PORT"],
            dbname=os.environ["DB_NAME"],
            user=db_user,
            password=db_password,
            connect_timeout=5,
            sslmode="require"
        )

        # 疎通確認
        cur = conn.cursor()
        cur.execute("SELECT 1;")
        result = cur.fetchone()

        cur.close()
        conn.close()

        return {
            "statusCode": 200,
            "body": f"DB connection OK. Result={result[0]}"
        }

    except Exception as e:
        return {
            "statusCode": 500,
            "body": f"DB connection FAILED: {str(e)}"
        }
