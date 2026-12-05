#!/bin/bash
#Dl run_jobs.sh 2020 call PBSSub or runs jobs locally, for one or many sources.
#Requires included version PBSSub, working in batch mode and on both clusters,
#  and taking extra arguments.
source ~/DLG4ModuSim_setup.sh  #your setup script, must be the sh version.

main () {
    #Partition/Queue Selection.
    #type a SLURM patition name.  Use quotes to include extra sbatch args in one string.
    #Use sinfo to list partitions.
    #This MIGHT still work on PBS, but it's completely on your own now.
    queue_num="core_s --qos=core_s --cpus-per-task=1"

    #.mac build and execute script:
    script=./run_gen_src.sh
    #if set, a final script to submit on cleanup.
    final_script=""
    #used to generate a unique name for the final script job if needed
    batch_tag=""

    #For testing, or only running maybe 1 small job per type, you can run without the queue
    use_queue=true
    #use_queue=false

    #List sources to simulate, you can use just one
    #sources=(U238 Th232 K40 U235 Pb210 Na22 I125 I126 Te121 Te121m Te123m Te125m Te127m H3)
    #sources=(U238 Th232 K40)
    sources=(Pa231 U238 Th232 K40 Th234)
    sample_shielding=(0 0 0 0 0)

    #How many events and jobs for each source
    #Very small numbers by default for initial testing.  Increase as needed.
    events=(100000 100000 100000 100000 100000)
    jobs=(200 200 200 200 200)
    #starting job number for each source, usually 1 is fine
    startjob=(1 1 1 1 1)

    run_jobs

    #change something and go again?
    # For sample shielding, U238 has many energies.  Need high statistics.
    sources=(U238)
    jobs=(2000)
    sample_shielding=(1 1 1 1 1)
    run_jobs

    #This runs external backgrounds for all isotopes without the sample
    sample_shielding=(0 0 0 0 0)  # not actually required.
    external_bkgd=(1 1 1 1 1)  #this overrides anyway.
    run_jobs
}

    ################Normally don't edit below here############################
    # ADDED: Submit the final script with a dependency on all the previous jobs.
final_job () {
    if [[ $use_queue == true ]]; then
      if [[ ${final_script} != "" ]]; then
          echo "All jobs submitted. Submitting final job with dependency on: $ALL_JOB_IDS"
BatchSub <<- EOF #here-document with expansion and indention
"cleanup_script_${batch_tag}"
$final_script
1
1
${queue_num} --dependency=afterany:${ALL_JOB_IDS}
EOF

      fi
    else
      echo "Local run complete."
      eval ${final_script}
    fi

}




run_jobs() {
    JOB_IDS_TEMP_FILE="batchsub_ids.tmp"
    #Let's do it
    for ((i=0;i<${#sources[@]};i++))
    do
        #Add extra custom arguments for your run_gen_src.sh after ${PWD}
        #These will start as $5 in run_gen_src.sh
        #Note that the queue_num argument gets inserted by PSSub as argument 1 to run_gen_src.sh.
        #but is added explicitly  here for direct local running.
        if [[ ${sample_shielding[i]} == 1 ]]; then
            options="--sample-shielding"
            prefix="ext_bkg_"${sources[i]}_
        elif [[ ${external_bkgd[i]} == 1 ]]; then
            options="--external-bkgd"
            prefix="bkg_shielding_"${sources[i]}_
        fi

        if [[ $use_queue == true ]]; then
#Can't reliably indent heredoc in bash:
#  Just a symlink to custom PBSSub, but helps prevent calling a "cupsoft" version by accident.
BatchSub <<- EOF #here-document with expansion and indention
${prefix}${sources[i]}_
$script ${events[i]} ${sources[i]} ${PWD} ${options}
${startjob[i]}
$((startjob[i]+jobs[i]-1))
${queue_num}
EOF

   # ADDED: Read the job IDs from the temporary file after each BatchSub call
    # This file will contain the IDs from the *most recent* BatchSub invocation.
    CURRENT_BATCHSUB_JOB_IDS=$(cat "$FIXED_JOB_IDS_TEMP_FILE")
    echo "BatchSub for ${sources[i]} submitted Job IDs: $CURRENT_BATCHSUB_JOB_IDS"

    # ADDED: Accumulate these IDs into the master list
    if [ -z "$ALL_JOB_IDS" ]; then
        ALL_JOB_IDS="$CURRENT_BATCHSUB_JOB_IDS"
    else
        ALL_JOB_IDS="$ALL_JOB_IDS:$CURRENT_BATCHSUB_JOB_IDS"
    fi

    # Clear the temporary file immediately after reading it
    # This ensures the next BatchSub call starts with an empty file.
    echo "" > "$JOB_IDS_TEMP_FILE"

        else  # run locally:
        for ((j=${startjob[i]};j<${startjob[i]}+${jobs[i]};j++))
        do
            $script $j ${events[i]} ${sources[i]} ${PWD} ${options}
        done
        fi
    done


}

main "$@"
final_job
