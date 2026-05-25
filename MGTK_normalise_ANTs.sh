list=$1
sourcedir=$2
targetdir=$3
REFdata=$4
map_type=$5

cd $sourcedir

for subjname in $(cat "$list"); do 
	
    echo "registering " "$subjname"
    
    nbl_register_brain_using_ants -i "$sourcedir"/"$subjname"_"$map_type".nii -r "$REFdata" -o "$targetdir"/"$subjname"_MNI_
    
    convert_ants_to_mgtk -m "$sourcedir"/"$subjname"_"$map_type".nii -f "$REFdata" -a "$targetdir"/"$subjname"_MNI_0GenericAffine.mat -w "$targetdir"/"$subjname"_MNI_1InverseWarp.nii.gz

    mv "$targetdir"/"$subjname"_MNI_0GenericAffine_FSL.mat "$targetdir"/"$subjname"_affine2mni.mat
    mv "$targetdir"/"$subjname"_MNI_1InverseWarp_4D.nii.gz "$targetdir"/"$subjname"_warp2mni.nii.gz

done


