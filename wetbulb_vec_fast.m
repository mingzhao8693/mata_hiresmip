function Tw = wetbulb_vec_fast(Td,RH,P)
% Vectorized wet-bulb temperature calculation using bisection.
%
% Td : dry-bulb temperature (deg C)
% RH : relative humidity (0-1)
% P  : surface pressure (kPa)
% Tw : wet-bulb temperature (deg C)

if nargin < 3
    P=101.325;
end

% Saturation vapor pressure (kPa)
es=@(T) 0.61078.*exp(17.27.*T./(T+237.3));

% Actual vapor pressure
e=RH.*es(Td);

% Precompute pressure-dependent coefficient
AP=0.00066.*P;

% Bisection bounds
Tlow=Td-50;
Thigh=Td;

% Fixed number of iterations
for iter=1:16

    Tw=(Tlow+Thigh).*0.5;

    fmid=e-es(Tw)+AP.*(Td-Tw);

    id=(fmid>0);

    Tlow(id)=Tw(id);
    Thigh(~id)=Tw(~id);

end

% Final estimate
Tw=(Tlow+Thigh).*0.5;

% Preserve missing values
Tw(isnan(Td) | isnan(RH) | isnan(P))=NaN;

end
