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
    --security-groups "roboshop-common" "roboshop-mongodb" \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-${instance}}]" \
    --query 'Instances[0].InstanceId' \
    --output text 
    )
echo "$instanceId"

    if [ ${instance} != "frontend" ]; then
        ID=$( aws ec2 describe-instances \
        --instance-ids ${instanceId} \
        --query 'Reservations[*].Instances[*].PrivateIpAddress' \
        --output text 
        )
        echo "${instance} id: ${ID}"
    else
       ID=$( aws ec2 describe-instances \
            --instance-ids ${instanceId} \
            --query 'Reservations[*].Instances[*].PublicIpAddress' \
            --output text
           )
        echo "${instance} id: ${ID}"
    fi

    
done