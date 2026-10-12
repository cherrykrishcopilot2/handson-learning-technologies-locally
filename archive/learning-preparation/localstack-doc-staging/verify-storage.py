"""Create harmless lab fixtures and prove local storage writes and reads."""
# boto3 is the AWS software development kit included in the emulator image.
import boto3
# These exceptions let us distinguish an existing bucket or table from a failure.
from botocore.exceptions import ClientError

# Force every SDK request to the emulator inside this container.
# Dummy credentials identify a local test account. They are not activation tokens.
settings = dict(endpoint_url="http://127.0.0.1:4566", region_name="us-east-1",
                aws_access_key_id="test", aws_secret_access_key="test")
s3 = boto3.client("s3", **settings)
db = boto3.client("dynamodb", **settings)
# Use reserved learning names. Do not change unrelated objects or tables.
bucket = "order-processing-lab-artifacts"
table = "order-processing-lab-orders"
try:
    # Create the bucket in the default region.
    s3.create_bucket(Bucket=bucket)
except ClientError as error:
    # Repeated verification can use this test account's existing bucket.
    if error.response["Error"]["Code"] != "BucketAlreadyOwnedByYou":
        raise
# Store an identifiable sample object. A repeat run replaces only this fixture.
payload = b"Order Processing Lab storage check\n"
s3.put_object(Bucket=bucket, Key="learning/storage-check.txt", Body=payload)
# Read back the actual stored bytes, then compare them to the intended bytes.
actual = s3.get_object(Bucket=bucket, Key="learning/storage-check.txt")["Body"].read()
assert actual == payload, "S3 returned different object content"
print("PASS: S3 bucket, object write and object read")
try:
    # order_id is the string partition key. It identifies each order record.
    # On-demand billing is an emulated table setting; no real AWS table is created.
    db.create_table(TableName=table,
                    KeySchema=[{"AttributeName": "order_id", "KeyType": "HASH"}],
                    AttributeDefinitions=[{"AttributeName": "order_id", "AttributeType": "S"}],
                    BillingMode="PAY_PER_REQUEST")
except ClientError as error:
    # Keep a table that already exists. Do not hide other API errors.
    if error.response["Error"]["Code"] != "ResourceInUseException":
        raise
# Wait for the table before writing. Retry for at most 60 seconds.
db.get_waiter("table_exists").wait(TableName=table, WaiterConfig={"Delay": 2, "MaxAttempts": 30})
# Replace only the learning fixture record on repeated runs.
item = {"order_id": {"S": "learning-storage-check"}, "status": {"S": "created"}}
db.put_item(TableName=table, Item=item)
# Request a consistent read to check the value that was just written.
readback = db.get_item(TableName=table, Key={"order_id": item["order_id"]}, ConsistentRead=True)
assert readback.get("Item") == item, "DynamoDB returned a different record"
print("PASS: DynamoDB table, record write and record read")
print("Fixtures remain available for learning. Recreate them after an emulator restart.")
