function v=interp_var_parallel(var,s)
  v=var; disp('interp_var_parallel.........................');
  lonx=s.lon; latx =s.lat;
  for k=1:length(v);
    v(k).a=interp_grid_parallel(v(k).a,lonx,latx,v(k).lon,v(k).lat);
    v(k).lat=latx;
    v(k).lon=lonx;
  end
  return
