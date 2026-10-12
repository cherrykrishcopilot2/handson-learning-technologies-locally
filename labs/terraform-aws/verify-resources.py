"""Inspect only this lab's resources through LocalStack's AWS-compatible APIs."""
# argparse reads the operation and resource prefix supplied by the PowerShell helper.
import argparse
# json serializes a harmless order message for the queue test.
import json
# boto3 is the AWS client library already installed in the pinned LocalStack image.
import boto3

# Accept only the operations implemented by this lab helper.
parser = argparse.ArgumentParser(description=__doc__)
# A mode chooses inspection, functional checks, deliberate drift, or absence verification.
parser.add_argument("--mode", choices=["inspect", "smoke", "drift", "absent"], required=True)
# The default matches the Terraform root. Supply the same prefix if you override it there.
parser.add_argument("--prefix", default="order-processing-lab-tf")
# This expected value belongs to the queue configuration, not an AWS credential.
parser.add_argument("--expected-visibility", type=int, default=30)
# Parse arguments after the Python script's standard-input filename.
args = parser.parse_args()
# Reject a prefix outside this lesson before sending resource requests.
if not args.prefix.startswith("order-processing-lab-tf"):
    raise ValueError("Only the Terraform learning prefix is permitted")

# Every client is forced to the emulator inside its existing Docker container.
# Dummy credentials identify the same local account as the Terraform AWS provider.
settings = dict(endpoint_url="http://127.0.0.1:4566", region_name="us-east-1",
                aws_access_key_id="test", aws_secret_access_key="test", aws_session_token="test")
# Create clients for the three resource APIs; this does not provision any resource.
s3 = boto3.client("s3", **settings)
db = boto3.client("dynamodb", **settings)
sqs = boto3.client("sqs", **settings)
# Build the exact names declared by the reusable Terraform module.
bucket = args.prefix + "-artifacts"
table = args.prefix + "-orders"
queue = args.prefix + "-jobs"

# Absence checks inspect inventories without creating or deleting anything.
if args.mode == "absent":
    # Collect bucket names and compare only this lab's expected name.
    buckets = {item["Name"] for item in s3.list_buckets()["Buckets"]}
    # Use the paginator so a longer local inventory does not hide the target table.
    tables = {name for page in db.get_paginator("list_tables").paginate() for name in page["TableNames"]}
    # Prefix filtering limits the queue inventory to this lab's exact name and possible suffixes.
    urls = sqs.list_queues(QueueNamePrefix=queue).get("QueueUrls", [])
    # Compare the final path component to avoid mistaking another prefixed queue for this one.
    assert bucket not in buckets and table not in tables and all(url.rstrip("/").split("/")[-1] != queue for url in urls), "A Terraform lab resource still exists"
    print("PASS: the Terraform bucket, table and queue are absent")
else:
    # Inspect the bucket using the actual S3 API.
    s3.head_bucket(Bucket=bucket)
    # Read the table's identity, key schema and readiness.
    description = db.describe_table(TableName=table)["Table"]
    assert description["TableStatus"] == "ACTIVE", "DynamoDB table is not ready"
    assert description["KeySchema"] == [{"AttributeName": "order_id", "KeyType": "HASH"}], "Unexpected table key"
    # Resolve the exact queue through the local endpoint.
    queue_url = sqs.get_queue_url(QueueName=queue)["QueueUrl"]
    # Read actual queue settings and counts, not a Terraform state snapshot.
    attributes = sqs.get_queue_attributes(QueueUrl=queue_url, AttributeNames=["All"])["Attributes"]
    if args.mode == "drift":
        # Change one reversible setting outside Terraform. The root's desired value remains 30.
        sqs.set_queue_attributes(QueueUrl=queue_url, Attributes={"VisibilityTimeout": "60"})
        print("DRIFT: queue VisibilityTimeout changed to 60 seconds outside Terraform")
    else:
        # Confirm the live queue has the expected setting after creation or repair.
        assert int(attributes["VisibilityTimeout"]) == args.expected_visibility, "Queue visibility differs from the expected configuration"
        assert int(attributes["MessageRetentionPeriod"]) == 86400, "Queue retention differs from one day"
        print("PASS: bucket exists, table is ACTIVE, queue settings match")
        if args.mode == "smoke":
            # Reserve distinctive fixture names. Only these sample data are removed below.
            key = "learning/terraform-api-check.txt"
            order_key = {"order_id": {"S": "terraform-api-check"}}
            payload = b"Order Processing Lab Terraform API check\n"
            # Do not receive another user's messages if this dedicated lab queue is already in use.
            assert int(attributes["ApproximateNumberOfMessages"]) == 0 and int(attributes["ApproximateNumberOfMessagesNotVisible"]) == 0, "Queue must be empty before the smoke test"
            try:
                # Write a temporary receipt file, then compare the actual stored bytes.
                s3.put_object(Bucket=bucket, Key=key, Body=payload)
                assert s3.get_object(Bucket=bucket, Key=key)["Body"].read() == payload, "S3 readback differed"
                print("PASS: S3 object write and read")
                # Store an order record keyed by order_id, then request a consistent read.
                item = dict(order_key, status={"S": "created"}, quantity={"N": "2"})
                db.put_item(TableName=table, Item=item)
                assert db.get_item(TableName=table, Key=order_key, ConsistentRead=True).get("Item") == item, "DynamoDB readback differed"
                print("PASS: DynamoDB item write and read")
                # Send one order-processing job. The JSON body is application data, not Terraform state.
                body = json.dumps({"order_id": "terraform-api-check", "action": "process"})
                sent = sqs.send_message(QueueUrl=queue_url, MessageBody=body)
                # Long-poll for at most five seconds. Standard queues do not promise exactly-once delivery.
                messages = sqs.receive_message(QueueUrl=queue_url, MaxNumberOfMessages=1, WaitTimeSeconds=5).get("Messages", [])
                assert len(messages) == 1 and messages[0]["MessageId"] == sent["MessageId"] and messages[0]["Body"] == body, "SQS message readback differed"
                # Delete only the message received for this test, using its receipt handle.
                sqs.delete_message(QueueUrl=queue_url, ReceiptHandle=messages[0]["ReceiptHandle"])
                print("PASS: SQS message send, receive and delete")
            finally:
                # Remove only the named storage fixtures so the Terraform bucket can be destroyed safely.
                s3.delete_object(Bucket=bucket, Key=key)
                db.delete_item(TableName=table, Key=order_key)
            print("PASS: temporary storage fixtures removed; infrastructure remains")
