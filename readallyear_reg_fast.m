function [var,time]=readallyear_reg_fast(v,exd,varn,exf1,exf2,exf3,opt,lev)
% Read daily or subdaily NetCDF data.
% Preallocate arrays and read only the selected region.
% No Parallel Computing Toolbox required.

tpath=v.tpath;
expn=v.expn;
yr1=v.yr1;
nyr=v.nyr;

dbeg=v.d_beg(:);
dend=v.d_end(:);
no=length(dbeg);

nx=v.xe-v.xs+1;
ny=v.ye-v.ys+1;

% Number of records per day
switch opt
    case '6hr'
        n=4;
    case '3hr'
        n=8;
    otherwise
        n=1;
end

% Time indices within each year
t_beg=(dbeg-1)*n+1;
t_end=dend*n;

% Read a continuous time interval
tbeg=min(t_beg);
tend=max(t_end);
tcon=tend-tbeg+1;

% Define temporal groups
if v.do_yea==1

    sname={'ALL'};
    groups={1};

elseif v.do_sea==1

    sname={'DJF','MAM','JJA','SON'};
    groups={[1 no],2,3,4};

elseif v.do_hyr==1

    sname={'ONDJFM','AMMJJAS'};
    groups={[1 no],2};

else

    sname={'JAN','FEB','MAR','APR',...
           'MAY','JUN','JUL','AUG',...
           'SEP','OCT','NOV','DEC'};

    groups=num2cell(1:no);

end

ng=length(groups);

% Non-leap-year calendar
month_days=[31 28 31 30 31 30 ...
            31 31 30 31 30 31];

month_of_day=repelem(1:12,month_days);

% Precompute indices and preallocate output
for i=1:ng

    g=groups{i};

    ind=[];

    for j=g
        ind=[ind,t_beg(j):t_end(j)];
    end

    idx{i}=ind-tbeg+1;

    nt(i)=length(ind);

    doy=ceil(ind(:)/n);
    moy=month_of_day(doy);
    moy=moy(:);

    var(i).a=zeros(nt(i)*nyr,ny,nx,'single');

    var(i).dofy=repmat(single(doy),nyr,1);
    var(i).mofy=repmat(single(moy),nyr,1);

    var(i).year=repelem(single((1:nyr)'),nt(i));

    var(i).time=zeros(nt(i)*nyr,1);

    var(i).sname=sname(i);

    var(i).tbeg=ind(1);
    var(i).tend=ind(end);

    var(i).mbeg=moy(1);
    var(i).mend=moy(end);

end

% Read each year
for t=1:nyr

    yrt=yr1+t-1;
    yr=sprintf('%04d',yrt);

    % Construct filename
    if isempty(exf2)

        fn=strcat(tpath,expn,exd,...
                  exf1,yr,exf3,'.nc');

    else

        fn=strcat(tpath,expn,exd,...
                  exf1,yr,exf2,yr,...
                  exf3,varn,'.nc');

    end

    fprintf('Reading %s: %s\n',varn,fn);

    if t==1
        fn1=fn;
    end

    % Check file availability
    if exist(fn,'file')~=2

        warning('File does not exist: %s',fn);

        var=[];
        time=[];
        return

    end

    % Read time coordinate
    time=ncread(fn,'time',tbeg,tcon);
    time=time(:);

    % Read selected geographical region
    a=ncread(fn,varn,...
        [v.xs v.ys tbeg],...
        [nx ny tcon]);

    % Convert to single precision immediately
    a=permute(single(a),[3 2 1]);

    % Assign directly to preallocated arrays
    for i=1:ng

        id=(t-1)*nt(i)+(1:nt(i));

        var(i).a(id,:,:)=a(idx{i},:,:);
        var(i).time(id)=time(idx{i});

    end

    clear a

end

% Additional metadata
for i=1:ng

    var(i).varn=varn;

    var(i).fn1=fn1;
    var(i).fn2=fn;

    var(i).nyr=v.nyr;
    var(i).tyr=v.tyr;

    var(i).yr1=v.yr1;
    var(i).yr2=v.yr2;

    var(i).lat=v.lat;
    var(i).lon=v.lon;

end

end
