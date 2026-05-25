
Inputdir  = '/Users/flaviodellacqua/mywork/DATA/RACHEL/MEGA/SD/MEGA/0_TRK';
Targetdir = '/Users/flaviodellacqua/mywork/DATA/RACHEL/MEGA/SD/MEGA/0_TRK_C';

cd(Inputdir)

A=dir;
dirlength=length(A);



for i=1:dirlength

     if ~A(i).isdir

         if A(i).name(end-3:end)=='.trk'
             
             trackname=A(i).name;
             cd(Inputdir)
             [INFO, TRACTS]=NBL_readtrk(trackname);
             INFO.coord_shift=[1.5 1.5 0.5];
             [TRACTS2]=NBL_trk_FOV2MTX(INFO,TRACTS);
             INFO=rmfield(INFO,'coord_shift');
             cd(Targetdir)
             NBL_writetrk(INFO,TRACTS2,trackname)
         end
     end
end