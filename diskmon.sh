#!/bin/bash


#This tool monitors disk and give information about disk as easy readable form.



#Check root privileges

if [[ ${UID} -ne 0 ]]
then
	echo -e "\t\nroot privileges missing.\n"
        exit 1
fi

mapfile -t disks < <(fdisk -l | grep -e "Disk /dev/sd" -e "Disk /dev/nvme" | awk -F: '{ print $1 }')	#mapfile: it reads from stdin into an indexed Bash array

echo -e "Total number of disks: ${#disks[@]}\n"

for disk in "${disks[@]}" # ${disks[@]} expands to each element of the array as seperate words. "" seperates each element neatly otherwise the loop breaks. 
do
    echo -e "$disk"					 # "for disks in "${disls[@]}" takes each element of array disks[] and assign it to variable disk.

    DEV_NAM="${disk##* }"	#this is parameter expansion in bash. ##->greedy removal from the front of the string. '*' matches everything before space.
    				#this removal strips the 'Disk /dev/sda' to '/dev/sda' which is then passed as an argument.

	PARTITIONS=$(lsblk -pnlo NAME "${DEV_NAM}" | grep -E "^${DEV_NAM}(p)?[0-9]+$")   #fetches all the partition in the disk using regex.
   NOPAR=$(echo "${PARTITIONS}" | grep -c "^")				#calculates number of partition
   if [[ ${NOPAR} -eq 1 ]]
   then
	   NOPAR=0
   fi
   
   echo -e "Number of Partitions: ${NOPAR}\n"
    
    for part in $PARTITIONS
	    do
		    lsblk -nlo NAME,SIZE,FSUSED,FSUSE%,MOUNTPOINTS "$part" | while read -r NAME SIZE USAGE USAG_PER MOUNT	
	    do
		    if [[ -n "$MOUNT" ]]
		    then
			     echo -e "Device:     $NAME"
			     echo -e "Size:       $SIZE"
			     echo -e "Used(%):    $USAG_PER"
			     echo -e "Mount:      $MOUNT"
			     echo -e ""
		     else
			     echo -e "Device:	  $NAME"
			     echo -e "UNMOUNTED.\n"
		    fi
		    
	    done	     
	done
done
