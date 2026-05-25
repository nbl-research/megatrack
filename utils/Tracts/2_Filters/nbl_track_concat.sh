#!/bin/bash	

#function NBL_TRKconcat('name.trk','trk1.trk','trk2.trk',.... 'trkN.trk') 

#first argument - name of the track to be created
#variable number of arguments

n=1;
for i in $@ ; do 

	if test $n -eq 1 ; then

		tracks="'$i'";
	else
		tracks=$tracks,"'$i'";

	fi

	let "n= $n + 1";

done


########## running matlab function
matlab_exec=matlab
# writes the command into a file and opens Matlab to run that file
# have this in mind []=E_DTI_commandline(f_DWI,bval,bvec,f_mat)

function="NBL_TRKconcat";

X="${function}(${tracks})"

echo ${X} > matlab_command.m
#cat matlab_command.m
${matlab_exec} -nojvm -nodisplay -nosplash < matlab_command.m
# eventually add additional option for matlab which contnues running the command even if we close the command line

# eventually load some important values and then delete them again as the 
# file is deleted

rm matlab_command.m

####Call it by entering:
####./matlab_batcher.sh myfunction myinput
