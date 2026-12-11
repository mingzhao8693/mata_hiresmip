function [v]=ana_daily_extremes(tpath,expn,yr1,yr2,pct,opt,diag,latlon,do_trend,do_part,bsize,reso)
% Same intended diagnostics; separate output filename for validation.
% No Parallel Computing Toolbox required.
[CPD,CPV,CL,RV,RD,LV0,G,ROWL,CPVMCL,EPS,EPSI,GINV,RDOCP,T0,HLF]=thermconst;
epath=tpath; %default to set in tpath directory
fext0=strcat('_',num2str(yr1),'_',num2str(yr2),'_'); fext1=strjoin(string(latlon), '_');
fext2=strcat('_opt',num2str(opt),'_diag',num2str(diag),'_bsize',num2str(bsize));
fext=strcat(fext0,fext1,fext2);
if exist('reso','var'); fext=strcat('_',reso,fext0,fext1,fext2); end
fnmat=strcat(epath,expn,'/',expn,fext,'_read_daily_namerica_fast.mat'); disp(fnmat);
tpath1='./'; expn1='';
if exist('reso','var')
  if strcmp(reso,'c48')
    fn='atmos.static_c48.nc';  s=readts_grid_2d(tpath1,expn1,fn,latlon); s.fn=fn;
  elseif strcmp(reso,'c96')
    fn='atmos.static_c96.nc';  s=readts_grid_2d(tpath1,expn1,fn,latlon); s.fn=fn;
  end
end
atmos_data_dir='atmos_data';
if strcmp(atmos_data_dir,'atmos_data_240_480')
  fn=strcat(tpath,expn,'/atmos_static_240_480.nc'); 
else
  fn=strcat(tpath,expn,'/atmos.static.nc');
end
disp(fn);
v=readts_grid_2d(tpath,expn,fn,latlon,'c192'); v.latlon=latlon;

do_interp=exist('s','var')~=0;
if do_interp; v.s=s; else; v.s=v; end

a=ncread(fn,'land_mask'); v.lm_org=a';
a=a(v.xs:v.xe,v.ys:v.ye); a=a';  %figure; pcolor(a); shading flat; colorbar;
v.lm=a; v.lm(v.lm>=0.5)=1; v.lm(v.lm<0.5)=0; 
amean=mean(mean(v.aa0)); v.aa = v.aa0/amean;

v.tpath=tpath; v.expn=expn; v.yr1=yr1; v.yr2=yr2; v.nyr=yr2-yr1+1; v.tyr=[yr1:yr2]'; v.pct=pct;
v.opt=opt;           %opt=0: don't save yearly data; opt=1: save yearly data
opt1=0; v.opt1=opt1; %if FWI is to be computed here opt1 must be set to 1 so that variables are available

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
if v.do_mon
  v.d_beg=d.beg_mon; v.d_end=d.end_mon; v.mon=mon;
elseif v.do_sea
  v.d_beg=d.beg_sea; v.d_end=d.end_sea; v.sea=sea;
elseif v.do_hyr
  v.d_beg=d.beg_hyr; v.d_end=d.end_hyr; v.hyr=hyr;
else
  v.d_beg=d.beg_yea; v.d_end=d.end_yea; v.yea=yea;
end
nbin=[];
varn='ps'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
for k=1:length(var); var(k).a=var(k).a*0.01; end; %og.psday=var; %unit:hPa
thresh=[]; v.psday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.psday.var needed for further cal.
clear var;
varn='pr'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
for k=1:length(var); var(k).a=var(k).a*86400; end; %og.prday=var; %unit:mm/day
thresh=[0.2 1 5 10 50 100 200 400 500];
v.prday=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
clear var;
varn='tas'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
for k=1:length(var); var(k).a=var(k).a-273.15; end; %og.tasday=var; %unit:C
thresh=[30 35 40]; v.tasday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.tasday.var needed for further cal.
for k=1:length(var); var(k).a=es_t_array(var(k).a+273.15); end;
thresh=[]; v.vpsday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.vpsday.var needed for further cal.
clear var;
varn='huss'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
thresh=[]; v.qvday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize); 
for k=1:length(var); var(k).a=e_qp_array(var(k).a,v.psday.var(k).a); end; %og.vpday=var;
thresh=[]; v.vpday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %v.psday.var needed for further cal.
for k=1:length(var); var(k).a=v.vpsday.var(k).a-v.vpday.var(k).a; end;
for k=1:length(var); id=var(k).a<=0; var(k).a(id)=0;  end; %og.vpdday=var;
thresh=[]; v.vpdday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize); 
for k=1:length(var); var(k).a=v.vpday.var(k).a./v.vpsday.var(k).a*100; end; 
for k=1:length(var); id=var(k).a>=100; var(k).a(id)=100; end;
for k=1:length(var); id=var(k).a<=0;   var(k).a(id)=0;   end; %og.rhxday=var; %unit:%
thresh=[10:10:90]; v.rhxday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
clear var;
varn='hurs'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
for k=1:length(var); id=var(k).a>=100; var(k).a(id)=100; end;
for k=1:length(var); id=var(k).a<=0;   var(k).a(id)=0;   end; %og.rhday=var; %unit:%
thresh=[10:10:90]; v.rhday=extremes_ana(var,pct,thresh,nbin,do_trend,1,bsize); %r.rhday.var neede for further cal.
% Dewpoint and wet-bulb: analyze one derived field at a time.
var1=var;
for k=1:length(var1)
    var1(k).a=dewpoint_frostpoint(v.tasday.var(k).a, ...
                                  v.rhday.var(k).a*0.01);
end
thresh=[30 35 40];
v.tdpday=extremes_ana(var1,pct,thresh,nbin,do_trend,opt,bsize);
clear var1;
for k=1:length(var)
    var(k).a=wetbulb_vec_fast(v.tasday.var(k).a, ...
        v.rhday.var(k).a*0.01,v.psday.var(k).a*0.1);
end
if opt==0
    v.psday=rmfield(v.psday,'var');
    v.tasday=rmfield(v.tasday,'var');
    v.rhday=rmfield(v.rhday,'var');
end
v.twbday=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
clear var;
varn='sfcWind'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
thresh=[10 20 30]; v.wsdday=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
clear var;
varn='tasmax'; ff='day'; exd=strcat('/',atmos_data_dir,'/daily/');
exf1='atmos_cmip.'; exf2='0101-'; exf3='1231.';
var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
for k=1:length(var); var(k).a=var(k).a-273.15; end; %og.tasmaxday=var; %unit:C
thresh=[30 35 40]; v.tasmaxday=extremes_ana(var,pct,thresh,nbin,do_trend,opt1,bsize);
clear var;
do_compute_fwihw=0;
if do_compute_fwihw==1
  v=compute_canadian_fwi(v);
  var=v.tasmaxday.var(1); a=var.a; %a(nday,nlat,nlon) for all year together
  dofy=var.dofy; mofy=var.mofy; year=var.year; time=var.time;
  pct_hw=[90 95]; win_hw=15;
  thresh=heatwave_threshold_grid(a,dofy,pct_hw,win_hw);
  ipct=2; thresh=squeeze(thresh(:,ipct,:,:)); 
  minlen=3; %minimum duration of days for tasmax exceeding threshhold for that day
  [hw2d,hwg,hwday,hwtmx]=detect_heatwaves_grid_new(a,thresh,minlen,year,mofy,dofy);
  nt=length(hwday(:,1,1)); nday=nt/v.nyr;
  v.hwday=reshape(hwday,v.nyr,nday,v.nlat,v.nlon);
else
  ff='day';  exd=strcat('/fwihw/'); exf1=strcat(expn,'_'); exf2=''; exf3='.fwihw';
  varn='prday_c'; var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
  thresh=[0.2 1 5 10 50 100 200 400 500]; nbin=[];
  v.prday_c=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  clear var;

  varn='tasmaxday_c';  var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
  thresh=[30 35 40]; v.tasmaxday_c=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
  clear var;

  names={'hwday1','hwtmx1','hwday2','hwtmx2','hwday3','hwtmx3'};
  thresh=[];
  for j=1:length(names)
    varn=names{j}; fprintf('Processing %s...\n',varn);
    var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
    v.(varn)=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize); clear var;
  end
  
  names={'ffmc','dmc','dc','isi','bui','fwi','dsr'}; thresh=10;
  for j=1:length(names)
    name=names{j}; varn=[name 'day']; fprintf('Processing %s...\n',varn);
    var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
    v.fwiday.(name)=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
    clear var;
  end
  for j=1:length(names)
    name=names{j}; varn=[name 'day_c']; fprintf('Processing %s...\n',varn);
    var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp);
    v.fwiday_c.(name)=extremes_ana(var,pct,thresh,nbin,do_trend,opt,bsize);
    clear var;
  end

end

if (diag==0);
  varlist={'prday','tasmaxday'};  v=clearvar(v,opt,varlist);
  disp(fnmat); save(fnmat,'v','-v7.3'); return;
end

v=clearvar(v,opt); 
save(fnmat,'v','-v7.3'); %save(fnmat,'v');

return

end

function var=read_field(v,exd,varn,exf1,exf2,exf3,ff,do_interp)
fprintf("Reading %s...\n",varn);
var=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,ff);
if do_interp
    var=interp_var_parallel(var,v.s);
end
end
