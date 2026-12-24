import sys

import boto3
from awsglue.utils import getResolvedOptions

args = getResolvedOptions(sys.argv, ["SOURCE", "TARGET"])
s3 = boto3.client("s3")
for page in s3.get_paginator("list_objects_v2").paginate(Bucket=args["SOURCE"], Prefix="events/"):
    for item in page.get("Contents", []):
        s3.copy_object(Bucket=args["TARGET"], Key=item["Key"], CopySource={"Bucket": args["SOURCE"], "Key": item["Key"]})
