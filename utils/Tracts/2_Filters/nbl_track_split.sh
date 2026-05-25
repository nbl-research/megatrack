#!/bin/bash	

#function NBL_TRKdivide(bigtrk, folderdestination)

#first argument - track to divide back to individual subjects
#second argument - destination folder (optional)


########## running matlab function
matlab_exec=matlab
# writes the command into a file and opens Matlab to run that file
# have this in mind []=E_DTI_commandline(f_DWI,bval,bvec,f_mat)

function="NBL_TRKdivide";

if [ $# -ne 2 ]; then

bigtrk=$1;

X="${function}('${bigtrk}')"

else 

bigtrk=$1;
folderdestination=$2;

X="${function}('${bigtrk}','${folderdestination}')"

fi

echo ${X} > matlab_command.m
#cat matlab_command.m
${matlab_exec} -nojvm -nodisplay -nosplash < matlab_command.m
# eventually add additional option for matlab which contnues running the command even if we close the command line

# eventually load some important values and then delete them again as the 
# file is deleted

rm matlab_command.m

####Call it by entering:
####./matlab_batcher.sh myfunction myinput
