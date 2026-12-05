#!/bin/sh
#Process MC analysis after simulation
# This is an "as-is" convenience script without promises.  
#Creates analysis directory, generates histograms, and fits MC efficiencies and shielding.

SrcDir=~/HpgeAnalysis/src
gdsetup=~dleonard/gdsetup.sh
mkdir ./analysis
cp -r $SrcDir/* ./analysis/
cd ./analysis
echo
echo Edit the histogram configuration, particularly the isos list.  Save \(cntrl-s\) and exit to continue.
gedit -s ./data_proc/make_histograms.C
echo Edit the fit configuratoin, particularly the isos list and prefix enabling.  Save \(cntrl-s\) and exit to continue the analysis.
gedit -s ./loop-mc.py
root -q ./data_proc/make_histograms.C
source $gdsetup
gdfit_init
./loop-mc.py
