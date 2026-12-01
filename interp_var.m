function v=interp_var(var,s)
  v=var; disp('interp_var.........................');
  lonx=s.lon; latx =s.lat;
  for k=1:length(v);
    v(k).a=interp_grid(v(k).a,lonx,latx,v(k).lon,v(k).lat);
    v(k).lat=latx;
    v(k).lon=lonx;
  end
  return
