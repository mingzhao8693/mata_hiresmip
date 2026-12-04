function varo=interp_grid_parallel(vari,lonx,latx,lon,lat,opt)

% Interpolate from lat/lon to latx/lonx

lon(1)   = min(lon(1),lonx(1));
lon(end) = max(lon(end),lonx(end));
lat(1)   = min(lat(1),latx(1));
lat(end) = max(lat(end),latx(end));

[latx,lonx] = meshgrid(lonx,latx);
[lat,lon]   = meshgrid(lon,lat);

n = ndims(vari);

nlatx = size(latx,1);
nlonx = size(latx,2);

if n==2

    varo = interp2(lat,lon,vari,latx,lonx);

elseif n==3

    nt = size(vari,1);

    % Preallocate output array
    varo = zeros(nt,nlatx,nlonx,'like',vari);

    parfor t=1:nt

        a = squeeze(vari(t,:,:));
        b = interp2(lat,lon,a,latx,lonx);

        varo(t,:,:) = b;

    end

elseif n==4

    nm = size(vari,1);
    nt = size(vari,2);

    % Preserve original output dimension order
    varo = zeros(nt,nm,nlatx,nlonx,'like',vari);

    parfor t=1:nt

        bt = zeros(nm,nlatx,nlonx,'like',vari);

        for m=1:nm

            a = squeeze(vari(m,t,:,:));
            b = interp2(lat,lon,a,latx,lonx);

            bt(m,:,:) = b;

        end

        varo(t,:,:,:) = bt;

    end

end

end
