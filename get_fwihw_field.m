function [v1]=get_fwihw_field(v)
  v1.hwf_c = v.hwday2.yr_av;
  v1.hwi_c = v.hwtmx2.yr_av;
  v1.fwi_c = v.fwiday_c.fwi.yr_pct;
