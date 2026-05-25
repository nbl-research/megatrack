#!/bin/bash	

#function track_dissection (track_file,Dissection_name,ROIa,ROIb)

#first argument - file to be dissected
#second argument - output name of track_file
#third argument /fourth (optional) arguments - regions of interest to dissect the track with

########## running matlab function
matlab_exec=matlab
# writes the command into a file and opens Matlab to run that file
# have this in mind []=E_DTI_commandline(f_DWI,bval,bvec,f_mat)

function="track_dissection";
track_file="$1";
Dissection_name="$2";
ROIa="$3";
ROIb="$4";


X="${function}('${track_file}','${Dissection_name}','${ROIa}','${ROIb}')"


echo ${X} > matlab_command_$1.m
#cat matlab_command_$1.m
${matlab_exec} -nojvm -nodisplay -nosplash < matlab_command_$2.m
# eventually add additional option for matlab which contnues running the command even if we close the command line

# eventually load some important values and then delete them again as the 
# file is deleted

rm matlab_command_$1.m

####Call it by entering:
####./matlab_batcher.sh myfunction myinput
