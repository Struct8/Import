import base64
import json


def handler(event, context):
    """Drops what is no JSON and ends every record with a line break."""
    records = []
    for record in event["records"]:
        try:
            data = json.loads(base64.b64decode(record["data"]))
            line = (json.dumps(data) + "\n").encode()
            records.append({"recordId": record["recordId"], "result": "Ok", "data": base64.b64encode(line).decode()})
        except ValueError:
            records.append({"recordId": record["recordId"], "result": "ProcessingFailed", "data": record["data"]})
    return {"records": records}
