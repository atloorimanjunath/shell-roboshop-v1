#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="manjudev.store"
scripts_dir=$(dirname "$(realpath "$0")")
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

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file
validate $? "catalogue enable and install"

node -v

sudo id "roboshop" &>> $logs_file

if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "catalogue user create"
else
    echo -e "$(timestamp) catalogue user already exit...${Y}[INFO]${N}"
fi

rm -rf /app

mkdir -p /app &>> $logs_file
validate $? "app created"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip &>> $logs_file
validate $? "dwonloaded the catalogue code files"

cd /app
validate $? "change dir app"

unzip /tmp/catalogue.zip 
validate $? "unzip the files"

npm install &>> $logs_file
validate $? "npm install....." 

sed -i "s/DOMAIN_NAME/${domain_name}/g" "$scripts_dir/catalogue.service" &>> $logs_file

cp "$scripts_dir/catalogue.service" "/etc/systemd/system/catalogue.service" &>> $logs_file
validate $? "change configuration file"

systemctl daemon-reload &>> $logs_file
systemctl enable catalogue &>> $logs_file
systemctl start catalogue &>> $logs_file
validate $? "enable and start catalogue"

#load master data

cp $scripts_dir/mongo.repo /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "add the mongodb repo to catalogue"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "install mongodb"

product_count=mongosh --host mongodb.${domain_name} --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' &>> $logs_file

if [ "$product_count" == 0 ]; then
    gosh --host mongodb.${domain_name} </app/db/master-data.js &>> $logs_file
    validate $? "products are loding...."
else
    echo "$(timestamp) [INFO] products already loaded...."
fi

systemctl restart catalogue &>> $logs_file
systemctl status catalogue &>> $logs_file
curl http://localhost:8080/health &>> $logs_file

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds" | tee -a $logs_file
echo "$(timestamp) [INFO] ====script ended time ====" | tee -a $logs_file
