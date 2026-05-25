list=$1

for subjname in $(cat "$list"); do

 convert_ants_to_mgtk -m ./../HCP_NIH2023_MGTK/DWI/"$subjname".nii -f ./../HCP_NIH2023_Template/average_template_diffeo_6_FA.nii -a   "$subjname"_N1_DT_aff.txt -w "$subjname"_N1_DT_def_MINV.nii

mv ./"$subjname"_N1_DT_aff_FSL.mat ./../HCP_NIH2023_MGTK/MGTK/1_TMP/"$subjname"_affine2mni.mat
mv ./"$subjname"_N1_DT_def_MINV_4D.nii.gz ./../HCP_NIH2023_MGTK/MGTK/1_TMP/"$subjname"_warp2mni.nii.gz

done
