#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="manjudev.store"
hosted_zone_id="Z08059403V39DFHFYYXG0"

for instance in $@
do
    echo "creating the instance $instance"
done