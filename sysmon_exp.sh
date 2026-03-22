#! /bin/bash

#This tool is a systme health monitoring tool


#CPU usage

CPU_US=$(top -bn1 | grep "Cpu(s):" | awk '{print 100 - $8}')

#Memory Usage

MEM_USG=$(free -m | awk '/Mem:/ {printf "%.2f\n",$3/$2*100}')

#Disk Usage

DISK_USG=$(df -h / | awk 'NR==2 {print $5}')

#Load average

LOAD_AVG=$(uptime | awk -F'load average:' '{printf $2}')

echo -e "Disk Usage\t:$DISK_USG"
echo -e "Memory Usage\t:$MEM_USG%"
echo -e "CPU Usage\t:$CPU_US%"
echo -e "Load Usage($(nproc))\t:$LOAD_AVG"

echo -e "\n Top 10 Processes \n"
ps -eo pid,user,%cpu --sort=-%cpu | head -10

#Load average






