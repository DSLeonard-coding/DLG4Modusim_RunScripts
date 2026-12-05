echo total jobs 
squeue -u $USER | grep  $USER | grep -c -v " CD "
echo running jobs 
squeue -u $USER | grep $USER | grep -c " R "
echo queued jobs 
squeue -u $USER | grep $USER | grep -c " PD "
echo completing jobs 
squeue -u $USER | grep $USER | grep -c " CG "
echo other jobs 
squeue -u $USER | grep $USER| grep -v  R  | grep -v " CG " |grep -c -v " PD "
if [[ $1 == "-v" ]]; then
  echo other jobs listing:
  squeue -u $USER | grep $USER | grep -v  R  | grep -v " CG " |grep -v " PD "
fi


# 1. Define your array of partitions
partitions=("core_s" "core_m" "core_l")

# 2. Loop through the array

echo "Simple Summary including pending"
echo
for part in "${partitions[@]}"; do
    # Count Running
    run=$(squeue -p "$part" -t RUNNING -h -o "%C" | awk '{c+=$1; j++} END {printf "R_Jobs: %-3d R_Cores: %-4d", j, c}')
    # Count Pending
    pen=$(squeue -p "$part" -t PENDING -h -o "%C" | awk '{c+=$1; j++} END {printf "PD_Jobs: %-3d PD_Cores: %-4d", j, c}')
    
    printf "Partition: %-15s | %s | %s\n" "$part" "$run" "$pen"
done
echo
echo
echo  "Advanced stats:"


total_jobs=0; total_cores=0; total_mem=0

echo "-------------------------------------------------------------------------------------------------------"
printf "%-15s | %-6s | %-8s | %-10s | %-10s | %-10s\n" "Partition" "Jobs" "Cores" "Mem(GB)" "GB/Job" "GB/Core"
echo "-------------------------------------------------------------------------------------------------------"

for part in "${partitions[@]}"; do
    stats_raw=$(squeue -p "$part" -t RUNNING -h -o "%C %m" | awk '
    {
        j++; 
        num_cores = $1;
        c += num_cores;

        # Get the memory value and unit
        val = substr($2, 1, length($2)-1);
        unit = toupper(substr($2, length($2)));
        
        # Normalize unit to GB
        if (unit == "M") { mem_val = val / 1024 }
        else if (unit == "G") { mem_val = val }
        else if (unit == "T") { mem_val = val * 1024 }
        else { mem_val = $2 / 1024 }

        # IMPORTANT: Multiply mem_val by cores because it is Per-Core allocation
        job_total_mem = mem_val * num_cores;
        m += job_total_mem;

    } END { 
        gpj = (j > 0) ? m / j : 0;
        gpc = (c > 0) ? m / c : 0;
        printf "%d %d %.2f %.2f %.2f", j, c, m, gpj, gpc 
    }')

    read p_jobs p_cores p_mem p_gpj p_gpc <<< "$stats_raw"

    printf "%-15s | %-6d | %-8d | %-10.2f | %-10.2f | %-10.2f\n" \
           "$part" "$p_jobs" "$p_cores" "$p_mem" "$p_gpj" "$p_gpc"

    total_jobs=$((total_jobs + p_jobs))
    total_cores=$((total_cores + p_cores))
    total_mem=$(echo "$total_mem + $p_mem" | bc)
done

# Final Grand Total Math
if [ "$total_jobs" -gt 0 ]; then
    total_gpj=$(echo "scale=2; $total_mem / $total_jobs" | bc)
    total_gpc=$(echo "scale=2; $total_mem / $total_cores" | bc)
else
    total_gpj=0; total_gpc=0
fi

echo "-------------------------------------------------------------------------------------------------------"
printf "%-15s | %-6d | %-8d | %-10.2f | %-10.2f | %-10.2f\n" \
       "GRAND TOTAL" "$total_jobs" "$total_cores" "$total_mem" "$total_gpj" "$total_gpc"
echo "-------------------------------------------------------------------------------------------------------"
sinfo -p core_s -h -o "%D %m" | awk '{sum += ($1 * $2)} END {printf "Total Partition Memory: %.2f GB\n", sum/1024}'


#!/bin/bash

