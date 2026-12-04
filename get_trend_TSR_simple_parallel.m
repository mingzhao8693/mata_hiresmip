function v=get_trend_TSR_simple_parallel(x,xt,alpha)

disp('get_trend_TSR_simple_parallel...................');

% Ensure xt is a column vector
xt=xt(:);

[nsea,nyr,nlat,nlon]=size(x);

% Combine latitude and longitude dimensions
ngrid=nlat*nlon;
x=reshape(x,nsea,nyr,ngrid);

% Preallocate output arrays
trend =zeros(nsea,ngrid);
signif=zeros(nsea,ngrid);
pvalue=zeros(nsea,ngrid);

% Parallel computation over spatial grid points
parfor k=1:ngrid

    tr=zeros(nsea,1);
    sg=zeros(nsea,1);
    pv=zeros(nsea,1);

    for m=1:nsea

        y=squeeze(x(m,:,k));
        y=y(:);

        tr(m)=Theil_Sen_Regress(xt,y)*10;

        [sg(m),pv(m)]=Mann_Kendall(y,alpha);

    end

    trend(:,k) =tr;
    signif(:,k)=sg;
    pvalue(:,k)=pv;

end

% Compute mean and standard deviation
avg=mean(x,2);
sdd=std(x,1,2);

% Restore original spatial dimensions
v.xt=xt;
v.avg   =reshape(avg,   nsea,nlat,nlon);
v.std   =reshape(sdd,   nsea,nlat,nlon);
v.trend =reshape(trend, nsea,nlat,nlon);
v.signif=reshape(signif,nsea,nlat,nlon);
v.pvalue=reshape(pvalue,nsea,nlat,nlon);

end
