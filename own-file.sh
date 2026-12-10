#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="manjudev.store"
hosted_zone_id="Z08059403V39DFHFYYXG0"

for instance in $@
do
instanceId=$( aws ec2 run-instances \
    --image-id ${ami_id} \
    --count 1 \
    --instance-type ${instance_type} \
    --security-groups "roboshop-common" "roboshop-${instance}" \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-${instance}}]" \
    --query 'Instances[0].InstanceId' \
    --output text 
    )
echo "$instanceId"

    if [ ${instance} != "frontend" ]; then
        IP=$( aws ec2 describe-instances \
        --instance-ids ${instanceId} \
        --query 'Reservations[*].Instances[*].PrivateIpAddress' \
        --output text 
        )
        r53_record="${instance}.${domain_name}"
    else
       IP=$( aws ec2 describe-instances \
            --instance-ids ${instanceId} \
            --query 'Reservations[*].Instances[*].PublicIpAddress' \
            --output text
           )
        r53_record="${domain_name}"
    fi

    #update route 53 record with domain
    aws route53 change-resource-record-sets \
    --hosted-zone-id ${hosted_zone_id} \
    --change-batch '{
        "Changes": [{
        "Action": "UPSERT",
        "ResourceRecordSet": {
            "Name": "'${r53_record}'",
            "Type": "A",
            "TTL": 1,
            "ResourceRecords": [{"Value": "'${IP}'"}]
        }
        }]
    }'

    echo "$instance r53-record: $r53_record"
done