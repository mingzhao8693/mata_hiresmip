function v=get_trend_TSR_simple_parallel_fast(x,xt,alpha)

disp('get_trend_TSR_simple_parallel_fast...................');

xt=xt(:);

[nsea,nyr,nlat,nlon]=size(x);
ngrid=nlat*nlon;

assert(length(xt)==nyr,'Time dimension mismatch');
assert(nyr>=2,'At least two years are required');
assert(all(diff(xt)>0),'Time must be strictly increasing');

% Combine spatial dimensions
x=reshape(x,nsea,nyr,ngrid);

% Compute mean and standard deviation
avg=mean(x,2);
sdd=std(x,1,2);

% Rearrange to [nyr,nsea*ngrid]
Y=reshape(permute(x,[2 1 3]),nyr,[]);

nseries=size(Y,2);

% Precompute pairwise indices
[ii,jj]=find(tril(true(nyr),-1));

% Precompute time differences
dt=double(xt(ii)-xt(jj));

% Precompute Mann-Kendall constants
% No tie correction, consistent with original function
VarS=nyr*(nyr-1)*(2*nyr+5)/18;
StdS=sqrt(VarS);

% Two-sided critical value
pz=norminv(1-alpha/2,0,1);

% Number of time series per block
bsize=500;
nblock=ceil(nseries/bsize);

% Divide into blocks
bs=repmat(bsize,1,nblock);
bs(end)=nseries-bsize*(nblock-1);

Yblock=mat2cell(Y,nyr,bs);

% Release unnecessary arrays
clear Y x

% Preallocate output cells
TR=cell(1,nblock);
SG=cell(1,nblock);
PV=cell(1,nblock);

parfor k=1:nblock

    y=Yblock{k};

    % Pairwise differences
    % Shared by Theil-Sen and Mann-Kendall
    dy=y(ii,:)-y(jj,:);

    % Theil-Sen regression per decade
    tr=median(double(dy)./dt,1)*10;

    % Mann-Kendall S statistic
    S=sum(double(sign(dy)),1);

    % Continuity correction
    Z=(S-sign(S))/StdS;

    % Two-sided p-value
    pv=2*(1-normcdf(abs(Z),0,1));

    % Significance test
    sg=double(abs(Z)>pz);

    TR{k}=tr;
    SG{k}=sg;
    PV{k}=pv;

end

% Combine blocks
trend=[TR{:}];
signif=[SG{:}];
pvalue=[PV{:}];

% Restore original dimensions
v.xt=xt;
v.avg   =reshape(avg,   nsea,nlat,nlon);
v.std   =reshape(sdd,   nsea,nlat,nlon);
v.trend =reshape(trend, nsea,nlat,nlon);
v.signif=reshape(signif,nsea,nlat,nlon);
v.pvalue=reshape(pvalue,nsea,nlat,nlon);

end
