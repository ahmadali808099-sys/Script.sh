#!/bin/bash

BASE_DIR="$HOME/qemu-manager"
VM_DIR="$BASE_DIR/vms"
DISK_DIR="$BASE_DIR/disks"

mkdir -p "$VM_DIR"
mkdir -p "$DISK_DIR"

while true; do
clear
echo "=================================="
echo "        QEMU MANAGER MENU"
echo "=================================="
echo
echo "1) Install QEMU + noVNC"
echo "2) Create Virtual Machine"
echo "3) Start Machine"
echo "4) Stop Machine"
echo "5) Delete Machine"
echo "6) List Machines"
echo "0) Exit"
echo
read -p "Select Option: " OPTION

case $OPTION in

1) echo "Installing packages..."
   
   sudo apt update -y
   sudo apt install -y qemu-system-x86 qemu-utils novnc websockify curl wget
   
   echo "Installation completed."
   read -p "Press Enter..."
   ;;

2) read -p "Enter Machine Number: " NUM
   
   if [ -f "$VM_DIR/$NUM.conf" ]; then
   echo "ERROR: Machine number already exists."
   read -p "Press Enter..."
   continue
   fi
   
   read -p "Machine Name: " NAME
   read -p "RAM (MB): " RAM
   read -p "Disk (GB): " DISK
   read -p "CPU Cores: " CPU
   read -p "VNC Port Number (0,1,2...): " VNC
   
   if [ "$RAM" -lt 512 ]; then RAM=512; fi
   if [ "$DISK" -lt 5 ]; then DISK=5; fi
   if [ "$CPU" -lt 1 ]; then CPU=1; fi
   
   qemu-img create -f qcow2 "$DISK_DIR/$NUM.qcow2" "${DISK}G" >/dev/null 2>&1
   
   cat > "$VM_DIR/$NUM.conf" <<EOF
   NAME=$NAME
   RAM=$RAM
   DISK=$DISK
   CPU=$CPU
   VNC=$VNC
   EOF
   
   echo "Machine created successfully."
   read -p "Press Enter..."
   ;;

3) read -p "Enter Machine Number: " NUM
   
   if [ ! -f "$VM_DIR/$NUM.conf" ]; then
   echo "Machine not found."
   read -p "Press Enter..."
   continue
   fi
   
   source "$VM_DIR/$NUM.conf"
   
   if [ ! -f "$DISK_DIR/$NUM.qcow2" ]; then
   echo "Disk missing. Cannot start VM."
   read -p "Press Enter..."
   continue
   fi
   
   echo "Starting: $NAME"
   echo "VNC Display :$VNC"
   
   qemu-system-x86_64 
   -m "$RAM" 
   -smp "$CPU" 
   -drive file="$DISK_DIR/$NUM.qcow2",format=qcow2 
   -vnc :"$VNC" 
   -boot d &
   
   read -p "Press Enter..."
   ;;

4) read -p "Enter Machine Number: " NUM
   
   pkill -f "qemu.*$NUM"
   
   echo "Machine stopped."
   read -p "Press Enter..."
   ;;

5) read -p "Enter Machine Number: " NUM
   
   rm -f "$VM_DIR/$NUM.conf"
   rm -f "$DISK_DIR/$NUM.qcow2"
   
   echo "Machine deleted."
   read -p "Press Enter..."
   ;;

6) echo "Machines:"
   ls "$VM_DIR" 2>/dev/null | sed 's/.conf//'
   read -p "Press Enter..."
   ;;

7) exit 0
   ;;

*)
echo "Invalid option"
sleep 1
;;
esac

done
