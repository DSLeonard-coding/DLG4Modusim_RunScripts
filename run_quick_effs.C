#include "quick_effs.h"

void run_quick_effs(){ 
    quick_effs myeff;
    myeff.dir("./MCout"); // data directory
    myeff.isos({"Co60"});  // comma separated file prefixes.
    // energies for eacy sim.
    myeff.energies("Co60",{1173,1333});
    // list all detectors, presently fixed for all sims processed 
    // could make it a map too to get results for each detector from different sim.
    myeff.dets({6,14});  
    myeff.max_multiplicity(3); // consider events with all multiplicity less than this.
    myeff.print_effs();
}

