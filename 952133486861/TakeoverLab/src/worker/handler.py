import json
import os

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    for record in event["Records"]:
        order = json.loads(record["body"])
        table.put_item(Item={"id": order["id"], "note": order.get("note", "")})
        print(f"stored {order['id']}")
    return {"stored": len(event["Records"])}
