import json
import boto3
import os

dynamodb = boto3.resource('dynamodb')
table_name = os.environ['TABLE_NAME']
table = dynamodb.Table(table_name)

def lambda_handler(event, context):
    for record in event['Records']:
        s3_bucket = record['s3']['bucket']['name']
        s3_object = record['s3']['object']['key']

        table.put_item(
            Item={
                'id': s3_object,
                'bucket': s3_bucket
            }
        )
    return {
        'statusCode': 200,
        'body': json.dumps('Success')
    }
