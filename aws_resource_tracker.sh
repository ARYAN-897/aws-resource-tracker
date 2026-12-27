#!/bin/bash

#######################################################
# Author: Aryan
# Date: 26th-Dec
# Version: v1
#
# This script will report AWS resource usage
#######################################################

echo "========== S3 BUCKETS =========="
aws s3 ls

echo "========== EC2 INSTANCES =========="
aws ec2 describe-instances --region us-east-1 \
--query "Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType]" \
--output table

echo "========== LAMBDA FUNCTIONS =========="
aws lambda list-functions --region us-east-1 \
--query "Functions[*].[FunctionName,Runtime]" \
--output table

echo "========== IAM USERS =========="
aws iam list-users \
--query "Users[*].[UserName,CreateDate]" \
--output table
