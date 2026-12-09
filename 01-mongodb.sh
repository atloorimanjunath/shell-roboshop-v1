#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please run this script with sudo access.."
    exit 1
fi

mkdir -p $logs_folder

timestamp(){
    date "+%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "${2}..${R}FAILED${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}

echo "$(timestamp) [INFO] ====script started time ====" | tee -a $logs_file

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "mongodb repo"

dnf install mongodb-org -y &>>$logs_file
validate $? "mongodb instalation"

systemctl enable mongod
systemctl start mongod
validate $? "mongodb enable and start"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf &>> $logs_file
validate $? "mongodb.conf"

systemctl restart mongod &>> $logs_file
systemctl status mongod  &>> $logs_file

echo "$(timestamp) [INFO] ====script ended time ====" | tee -a $logs_file