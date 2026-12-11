function [v]=read_daily_namerica_obs(tpath,expn,yr1,yr2,pct,opt,diag,latlon,do_trend,do_part,bsize,reso)
[CPD,CPV,CL,RV,RD,LV0,G,ROWL,CPVMCL,EPS,EPSI,GINV,RDOCP,T0,HLF]=thermconst;
%tpath='/archive/Ming.Zhao/awg/2023.04/';
%expn ='c192_obs'; yr1=1950; yr2=2020; opt=0; do_trend=1; do_part=3; bsize=1;
%pct=[0.1 1 5 10 25 50 75 90 95 99 99.9]; latlon=[180 340 10 90]; latlon=[190 304 16 75]; diag=0;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%first setup output file name
epath=tpath; %default to set in tpath directory
fext0=strcat('_',num2str(yr1),'_',num2str(yr2),'_'); fext1=strjoin(string(latlon), '_');
fext2=strcat('_opt',num2str(opt),'_diag',num2str(diag),'_bsize',num2str(bsize));
fext=strcat(fext0,fext1,fext2);
if exist('reso','var'); fext=strcat('_',reso,fext0,fext1,fext2); end
fnmat=strcat(epath,expn,'/',expn,fext,'_read_daily_namerica_obs.mat'); disp(fnmat);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tpath1='./'; expn1='';
if exist('reso','var')
  if strcmp(reso,'c48')
    fn='atmos.static_c48.nc';  s=readts_grid_2d(tpath1,expn1,fn,latlon); s.fn=fn;
  elseif strcmp(reso,'c96')
    fn='atmos.static_c96.nc';  s=readts_grid_2d(tpath1,expn1,fn,latlon); s.fn=fn;
  elseif strcmp(reso,'c192')
    %fn='atmos.static_c192.nc'; s=readts_grid_2d(tpath1,expn1,fn,latlon); s.fn=fn;
  end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%
atmos_data_dir='atmos_data';
if strcmp(atmos_data_dir,'atmos_data_240_480')
  fn=strcat(tpath,expn,'/atmos_static_240_480.nc'); 
else
  fn=strcat(tpath,expn,'/atmos.static.nc');
end
disp(fn);
v=readts_grid_2d(tpath,expn,fn,latlon,'c192'); v.latlon=latlon;

if exist('s','var'); v.s=s; else; v.s=v;  end

a=ncread(fn,'land_mask'); v.lm_org=a';
a=a(v.xs:v.xe,v.ys:v.ye); a=a';  %figure; pcolor(a); shading flat; colorbar;
v.lm=a; v.lm(v.lm>=0.5)=1; v.lm(v.lm<0.5)=0; 
% $$$ v.nlat=length(v.lat); v.nlon=length(v.lon); v.ngrid=v.nlat*v.nlon;
% $$$ R0=6371.0e3; dtor=1./180.*pi;
% $$$ dlat=v.lat(round(v.nlat/2))-v.lat(round(v.nlat/2)-1);
% $$$ dlon=v.lon(round(v.nlon/2))-v.lon(round(v.nlon/2)-1);
% $$$ for i=1:v.nlat
% $$$   rad=v.lat(i)*dtor; %rad1=(v.lat(i)-0.5*dlat)*dtor;
% $$$   v.aa0(i,1:v.nlon)=(R0*cos(rad)*dlon*dtor) * (R0*dlat*dtor);
% $$$   v.dx (i,1:v.nlon)=(R0*cos(rad)*dlon*dtor);
% $$$   v.dy (i,1:v.nlon)=(R0*dlat*dtor);
% $$$   v.f  (i,1:v.nlon)= 2*pi/86400*sin(rad);
% $$$ end
% $$$ %i=v.nlat; rad1=(v.lat(i)+0.5*dlat)*dtor; v.dx1(i+1,1:v.nlon)=(R0*cos(rad1)*dlon*dtor);
amean=mean(mean(v.aa0)); v.aa = v.aa0/amean;
%fn='/home/Ming.Zhao/AM2p12b/warsaw/input_warsaw/mata_hiresmip/ca_precip_annual_mean_ERAI_grid.nc';
%a=ncread(fn,'precip'); a=a'; v.id_ca_org=a; a=a(v.ys:v.ye,v.xs:v.xe); v.id_ca=(a>0);

v.tpath=tpath; v.expn=expn; v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]'; v.pct=pct;
v.opt=opt;           %opt=0: don't save yearly data; opt=1: save yearly data
opt1=opt; v.opt1=opt1; %if FWI is to be computed here opt1 must be set to 1 so that variables are available

yea=[365];                                 ddd=cumsum(yea); d.beg_yea=[0 ddd(1:end-1)]+1; d.end_yea=ddd;
hyr=[90 183 92];                           ddd=cumsum(hyr); d.beg_hyr=[0 ddd(1:end-1)]+1; d.end_hyr=ddd;
sea=[59 92 92 91 31];                      ddd=cumsum(sea); d.beg_sea=[0 ddd(1:end-1)]+1; d.end_sea=ddd;
mon=[31 28 31 30 31 30 31 31 30 31 30 31]; ddd=cumsum(mon); d.beg_mon=[0 ddd(1:end-1)]+1; d.end_mon=ddd;

if do_part==1;
  v.do_yea=1; v.do_hyr=0; v.do_sea=0; v.do_mon=0;
elseif do_part==2
   v.do_yea=0; v.do_hyr=1; v.do_sea=0; v.do_mon=0;
elseif do_part==3
   v.do_yea=0; v.do_hyr=0; v.do_sea=1; v.do_mon=0;
elseif do_part==4
   v.do_yea=0; v.do_hyr=0; v.do_sea=0; v.do_mon=1;
end
%v.do_yea=1; v.do_hyr=0; v.do_sea=0; v.do_mon=0;
if v.do_mon
  v.d_beg=d.beg_mon; v.d_end=d.end_mon; v.mon=mon;
elseif v.do_sea
  v.d_beg=d.beg_sea; v.d_end=d.end_sea; v.sea=sea;
elseif v.do_hyr
  v.d_beg=d.beg_hyr; v.d_end=d.end_hyr; v.hyr=hyr;
else
  v.d_beg=d.beg_yea; v.d_end=d.end_yea; v.yea=yea;
end
vx=v; %temporarily store v for some use later on;

%m=0; %m=0: read annual data all together; m=1-12: read monthly data one at a time
nbin=[]; dirname='/daily_era5_remapcon/'; bsize1=1;
yr1=max(vx.yr1,1950); yr2=min(vx.yr2,2020);
assert(yr2>=yr1,'No overlapping ERA5 years');
v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]';
assert(mod(v.nyr,bsize)==0,'Number of years must be divisible by bsize');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface precip from ERA5: original res:0.25x0.25, 1950-2020; remapped conservatively to c192_grid(0.625x0.5) 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='tp'; ff='day'; dirname='/daily_era5_remapcon/';
exd=strcat('/',atmos_data_dir,dirname); exf1='ERA5_daily.'; exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); 
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); var(k).a=var(k).a*1000; end; %unit:mm/day
thresh=[0.2 1 5 10 50 100 200 400 500]; 
v.pr_era5=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%atmospheric variables from ERA5
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface pressure ps in unit of hPa
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='sp'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); var(k).a=var(k).a*0.01; end; %og.psday=var; %unit:hPa
thresh=[]; v.psday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.psday.var needed for further cal.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='t2m'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); 
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); var(k).a=var(k).a-273.15; end; %unit:C
thresh=[30 35 40]; v.tasday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.tasday.var needed for further cal.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute surface saturation vapor pressure vps in unit of hPa
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for k=1:length(var); var(k).a=es_t_array(var(k).a+273.15); end;
%for k=1:length(var); var2(k).a=es_t_array_tetens(var(k).a+273.15); end;
%for k=1:length(var); var3(k).a=es_t_array_ardenbuck(var(k).a+273.15); end;
%for k=1:length(var); var3(k).a=es_t_array_goffgratch(var(k).a+273.15); end; %og.vpsday=var;
thresh=[]; v.vpsday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.vpsday.var needed for further cal.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%ERA5 dewpoint temperature at 2m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='d2m'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:K
if exist('s','var'); var=interp_var_parallel(var,s); end;
thresh=[]; v.tdpday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%compute ERA5 2m vapor pressure (hPa), which is the saturation vapor
%pressure at dewpoint because the dew point temperature (k) is the
%temperature to which air must cooled at constant pressure and
%water-vapor content for it to become saturated
for k=1:length(var); var(k).a=es_t_array(var(k).a); end;
thresh=[]; v.vpday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize);
%compute ERA5 2 m vapor pressure deficit vpd = vps -vp
for k=1:length(var); var(k).a=v.vpsday.var(k).a-v.vpday.var(k).a; end;
for k=1:length(var); id=var(k).a<=0; var(k).a(id)=0;  end;
thresh=[]; v.vpdday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%compute ERA5 2 m relative humidity = vp / vps *100
for k=1:length(var); var(k).a=v.vpday.var(k).a./v.vpsday.var(k).a*100; end; 
for k=1:length(var); id=var(k).a>=100; var(k).a(id)=100; end;
for k=1:length(var); id=var(k).a<=0;   var(k).a(id)=0;   end; 
thresh=[]; v.rhday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); clear id;
%compute ERA5 specific humididy at 2m (kg/kg)
for k=1:length(var);
  e=v.vpday.var(k).a; ps=v.psday.var(k).a;
  var(k).a = 0.622.*e./(ps - 0.378.*e);
end; 
thresh=[]; v.qvday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize); clear e ps;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if opt==0
    v.vpsday=rmfield(v.vpsday,'var');
    v.vpday =rmfield(v.vpday,'var');
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute dewpoint and wet bulb temperatures
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
var1=var; var2=var; clear var;
for k=1:length(var1)
  tas  =v.tasday.var(k).a;    %unit: C
  rhday=v.rhday.var(k).a*0.01;%change unit from %(0-100) to fraction(0-1)
  psday=v.psday.var(k).a*0.1; %change unit from hPa to kPa
  var1(k).a=dewpoint_frostpoint(tas,rhday); %og.tdpday(k)=var(k);
  var2(k).a=wetbulb_vec_fast(tas,rhday,psday);   %og.twbday(k)=var(k);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear tas rhday psday
if opt==0
    v.psday =rmfield(v.psday,'var');
    v.tasday=rmfield(v.tasday,'var');
    v.rhday =rmfield(v.rhday,'var');
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
thresh=[30 35 40];
v.tdpddd=extremes_ana(var1,pct,thresh,nbin,do_trend,opt,bsize); clear var1;
v.twbday=extremes_ana(var2,pct,thresh,nbin,do_trend,opt,bsize); clear var2;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%ERA5 U at 10m (m/s)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='u10'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:m/s
if exist('s','var'); var=interp_var_parallel(var,s); end;
thresh=[]; v.uas=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%ERA5 V at 10m (m/s)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='v10'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:m/s
if exist('s','var'); var=interp_var_parallel(var,s); end;
thresh=[]; v.vas=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize);
%compute wind speed at 10m%%%%%
for k=1:length(var); var(k).a=sqrt(v.uas.var(k).a.^2+v.vas.var(k).a.^2); end;
thresh=[]; v.wsd=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if opt==0
    v.uas=rmfield(v.uas,'var');
    v.vas=rmfield(v.vas,'var');
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% daily max and min
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='t2mmax'; ff='day'; exd=strcat('/',atmos_data_dir,dirname); exf2='0101-'; exf3='1231.';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); 
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); var(k).a=var(k).a-273.15; end; %og.tasmaxday=var; %unit:C
thresh=[30 35 40]; v.t2mmax=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute heatwave statistics
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%compute or read in FWI
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
do_compute_fwihw=0;
if do_compute_fwihw==1
%compute Canadian FWI, required variables: prday, tasday, rhday, wsdday; tasmaxday, rhminday, wsdmaxday
  v=compute_canadian_fwi(v);
%perform heatwave analysis using tasmax and precomputed thresh duration of minlen
  var=v.t2mmax.var(1); a=var.a; %a(nday,nlat,nlon) for all year together
  dofy=var.dofy; mofy=var.mofy; year=var.year; time=var.time;
  pct_hw=[90 95]; win_hw=15;
%compute percentile values for a given day using a window size of 2 x win_hw
%the data include all years of that day with the specified window size
%using the window allows computing percentile even with only one year data
  thresh=heatwave_threshold_grid(a,dofy,pct_hw,win_hw);
%select a particular percentile value as threshhold for computing HW days
  ipct=2; thresh=squeeze(thresh(:,ipct,:,:)); 
%computing HW days using precomputed threshold tasmax value: thresh(365,nlat,nlon)
%hw2d(nlat,nlon): an array of HW structure containing all HW info for a given grid
%hwg: a structure of arrays (nyr nmon,nlat,nlon) including freq, dura, maxI meanI, maxI1, meanI1
%hwday(nday,nlat,nlon): a mask of HW day for any days and grids
  minlen=3; %minimum duration of days for tasmax exceeding threshhold for that day
  [hw2d,hwg,hwday,hwtmx]=detect_heatwaves_grid_new(a,thresh,minlen,year,mofy,dofy);
  nt=length(hwday(:,1,1)); nday=nt/v.nyr;
%  v.hwday=reshape(hwday,v.nyr,nday,v.nlat,v.nlon);
  v.hwday=reshape(hwday,nday,v.nyr,v.nlat,v.nlon); v.hwday=permute(v.hwday,[2 1 3 4]);
else
  ff='day';  exd=strcat('/fwihw/'); exf1=strcat(expn,'_'); exf2=''; exf3='.fwihw';
  varn='prday'; var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
  if exist('s','var'); var=interp_var_parallel(var,s); end;
  thresh=[0.2 1 5 10 50 100 200 400 500]; 
  v.prday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  
  varn='tasmaxday';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
  if exist('s','var'); var=interp_var_parallel(var,s); end;
  thresh=[30 35 40]; v.tasmaxday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  
% hwday1-3 and hwtmx1-3: HW calculations using 90th, 95th, 99th percentle taxmaxday as threshold
  names={'hwday1','hwtmx1','hwday2','hwtmx2','hwday3','hwtmx3'};
  thresh=[];
  for j=1:length(names)
    varn=names{j}; fprintf('Processing %s...\n',varn);
    var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
    if exist('s','var'); var=interp_var_parallel(var,s); end
    v.(varn)=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize); clear var;
  end
  
%%   varn='hwday1';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwday1=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%%   varn='hwtmx1';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwtmx1=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  
%% % hwday2 and hwtmx2: HW calculations with tasmax correction: pct=95;  
%%   varn='hwday2';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwday2=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%%   varn='hwtmx2';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwtmx2=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  
%% % hwday3 and hwtmx3: HW calculations with tasmax correction: pct=99;  
%%   varn='hwday3';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwday3=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
%%   varn='hwtmx3';  var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
%%   if exist('s','var'); var=interp_var_parallel(var,s); end;
%%   thresh=[]; v.hwtmx3=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);

 
  names={'ffmc','dmc','dc','isi','bui','fwi','dsr'}; thresh=10;
  for j=1:length(names)
    name=names{j}; varn=[name 'day']; fprintf('Processing %s...\n',varn);
    var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
    if exist('s','var'); var=interp_var_parallel(var,s); end
    v.fwiday.(name)=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
    clear var;
  end

  %% varn=["ffmcday","dmcday","dcday","isiday","buiday","fwiday","dsrday"];
  %% var1=readallyear_reg_fast_fwihw_all(v,exd,varn,exf1,exf2,exf3,ff);
  %% no=length(var1); 
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).ffmc; end; v.fwiday.ffmc=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).dmc;  end; v.fwiday.dmc =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).dc;   end; v.fwiday.dc  =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).isi;  end; v.fwiday.isi =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).bui;  end; v.fwiday.bui =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).fwi;  end; v.fwiday.fwi =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  %% thresh=[10]; for k=1:no; var(k).a=var1(k).dsr;  end; v.fwiday.dsr =extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
end

if (diag==0); varlist={'tp','tasmaxday','twbday'}; v=clearvar(v,opt,varlist);  save(fnmat,'v','-v7.3'); return; end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface precip from MSWEP: original res: 0.1x0.1, 1979-2020; remapped conservatively to c192_grid(0.625x0.5)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='precipitation'; ff='day'; dirname='/daily_mswep_remapcon/';
exd=strcat('/',atmos_data_dir,dirname); exf1='mswep.'; exf2='0101-'; exf3='1231.';
yr1=max(vx.yr1,1979); yr2=max(min(vx.yr2,2020),yr1); v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:mm/day
if exist('s','var'); var=interp_var_parallel(var,s); end;
thresh=[0.2 1 5 10 50 100 200 400 500];
v.pr_mswep=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface precip from GPCP1.3: original res: 1x1, 1997-2020; remapped conservatively to c192_grid(0.625x0.5)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='precip'; ff='day'; dirname='/daily_gpcpday13_remapcon/';
exd=strcat('/',atmos_data_dir,dirname); exf1='GPCP_daily.'; exf2='0101-'; exf3='1231.';
yr1=max(vx.yr1,1997); yr2=max(min(vx.yr2,2020),yr1); v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:mm/day
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); b=var(k).a; var(k).a(b<0 | isnan(b))=0; end; %set missing value to 0
thresh=[0.2 1 5 10 50 100 200 400 500];
v.pr_gpcp13=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize1); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface precip from GPCPDAY3.2: original res: 0.5x0.5, 2001-2020; remappedavg conservatively to c192_grid(0.625x0.5)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='precip'; ff='day'; dirname='/daily_gpcpday32_remapcon/';
exd=strcat('/',atmos_data_dir,dirname); exf1='GPCPDAY_L3.'; exf2='0101-'; exf3='1231.';
yr1=max(vx.yr1,2001); yr2=max(min(vx.yr2,2020),yr1); v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:mm/day
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); b=var(k).a; var(k).a(b<0 | isnan(b))=0; end; %set missing value to 0
thresh=[0.2 1 5 10 50 100 200 400 500];
v.pr_gpcp32=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%surface precip from GPM-IMERG: original res:0.1x0.1, 2000-2020; remapped conservatively to c192_grid(0.625x0.5) 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
varn='precip'; ff='day'; dirname='/daily_gpm_imerg_remapcon/';
exd=strcat('/',atmos_data_dir,dirname); exf1='GPM_IMERG_Daily.'; exf2='0101-'; exf3='1231.';
yr1=max(vx.yr1,2000); yr2=max(min(vx.yr2,2020),yr1); v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]';
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff); %unit:mm/day
if exist('s','var'); var=interp_var_parallel(var,s); end;
for k=1:length(var); b=var(k).a; var(k).a(b<0 | isnan(b))=0; end; %set missing value to 0
thresh=[0.2 1 5 10 50 100 200 400 500];
v.pr_gpm=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize1);

if (diag==1); varlist={'tp','tasmaxday','twbday'}; v=clearvar(v,opt,varlist);  save(fnmat,'v','-v7.3'); end

return

