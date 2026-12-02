#!/bin/sh
# One snapshot; CPU counters are converted to a delta in QML.
printf 'cpu='; sysctl -n kern.cp_time 2>/dev/null
printf 'battery='; sysctl -n hw.acpi.battery.life 2>/dev/null || echo -1
printf 'ac='; sysctl -n hw.acpi.acline 2>/dev/null || echo -1
printf 'volume='; mixer -o 2>/dev/null | awk -F= '/^vol.volume=/{split($2,a,":"); printf "%d\n",a[1]*100; found=1; exit} END{if(!found)print "?"}'
printf 'wifi='; ifconfig wlan0 2>/dev/null | awk '/status:/{print $2; found=1} END{if(!found)print "unknown"}'
printf 'ram='; sysctl -n vm.stats.vm.v_page_count vm.stats.vm.v_free_count vm.stats.vm.v_inactive_count 2>/dev/null | awk 'NR==1{t=$1} NR>1{f+=$1} END{if(t>0)printf "%d\n",100*(t-f)/t; else print "?"}'
