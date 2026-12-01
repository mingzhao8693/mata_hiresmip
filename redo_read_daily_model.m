%reload both model and obs to compute daily climatological biases

opath='/archive/Ming.Zhao/awg/2023.04/'; expo ='c192_obs'; fext ='_1950_2020';
fnmat=strcat(opath,expo,'/',expo,fext,'_c192_daily_climo_obs_climo.mat'); disp(fnmat); o=load(fnmat); o=o.v;

tpath='/archive/Ming.Zhao/awg/2023.04/';
expn0 ='c192L33_CM4X_amip_'; i1=1; i2=1;
for i=i1:i2
  expn=sprintf('%s%02d',expn0,i); 
  yr1=1950; yr2=2020; fext =strcat('_',num2str(yr1),'_',num2str(yr2));
  fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo.mat'); disp(fnmat); load(fnmat); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute model daily climo bias
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
  fday=30; v=compute_daily_model_bias(v,o,fday);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Save model daily climatological bias to mat file
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
  fext =strcat('_',num2str(yr1),'_',num2str(yr2));
  fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30.mat')
  save(fnmat,'v','-v7.3'); %save(fnmat,'v');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Save simplified model daily climatological bias to mat file
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
  fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30_B.mat')
  B=obtain_simplified_bias(v.c192am4);
  save(fnmat,'B','-v7.3'); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%write model daily bias to netcdf file%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
  fnout=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30.nc')
  write_model_bias(v, fnout)
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%for C96 models
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

opath='/archive/Ming.Zhao/awg/2023.04/'; expo ='c192_obs'; fext ='_1950_2020'; mod='c96'
fnmat=strcat(opath,expo,'/',expo,fext,'_',mod,'_daily_climo_obs_climo.mat'); disp(fnmat); o=load(fnmat); o=o.v;

tpath='/archive/Ming.Zhao/CMIP7/ESM4/DECK/';
expn0 ='ESM4.5-esm-historical-D151';
yr1=1950; yr2=2020; fext =strcat('_',num2str(yr1),'_',num2str(yr2));
fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo.mat'); disp(fnmat); load(fnmat); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute model daily climo bias
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fday=30; v=compute_daily_model_bias(v,o,fday);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Save model daily climatological bias to mat file
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fext =strcat('_',num2str(yr1),'_',num2str(yr2));
fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30.mat')
save(fnmat,'v','-v7.3'); %save(fnmat,'v');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Save simplified model daily climatological bias to mat file
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fnmat=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30_B.mat')
B=obtain_simplified_bias(v.c192am4);
save(fnmat,'B','-v7.3'); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%write model daily bias to netcdf file%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fnout=strcat(tpath,expn,'/',expn,fext,'_daily_climo_mod_climo_bias_f30.nc')
write_model_bias(v, fnout)
