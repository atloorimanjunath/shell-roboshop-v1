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

    echo "instance: ${instanceId}"

    if [ ${instance} -ne "frontend" ]; then
    echo "backend or data base"
    else
    echo "frontend"
    fi
done