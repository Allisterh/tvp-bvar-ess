function R = restrictions()
% IDENTIFYING RESTRICTIONS. This is the only file to edit to change the identification.
% One row per restriction:  shock | variable | sign | months after the shock | not in
%   sign   +1, -1, or 0 (exactly zero; only on impact, month 0)
%   not in [first last] month: dates when the restriction is not imposed ([]: always imposed)
%   Anything not listed is left free. "A-B" is the difference of two variables in levels.
%
% Effective lower bound, as the zero lower bound in Arias, Rubio-Ramirez, Shin and Waggoner:
% while the policy rate cannot move, the systematic response of rates to other shocks is not
% imposed; the restrictions on the monetary shock itself are kept. Here: deposit facility
% rate at or below zero, July 2012 (cut to 0%) to June 2022 (first hike in July 2022).
elb = [datetime(2012,7,1) datetime(2022,6,1)];
% Core is the HICP without energy and food. Responses of variables in growth rates are
% cumulated: a sign on IP, Core, Brent or EURUSD refers to its LEVEL after that many months.
%
% Timing. Activity and core prices do not move in the month of a monetary or financial
% shock. Demand moves activity at once and core prices within half a year. Energy and
% financial shocks take half a year to reach activity and a year to reach core prices.
%
% What separates the shocks (each pair disagrees in some month, also after changing the sign of one):
%   demand / supply        activity and core prices move together / in opposite directions
%   demand / monetary      rates and activity move together / in opposite directions
%   demand / financial     activity moves in the month of the shock / it does not
%   supply / monetary      oil rises / falls
%   supply / financial     core prices rise / fall
%   monetary / financial   rates rise / fall, while activity falls in both
% At the lower bound the rates no longer separate demand from monetary and monetary from
% financial; the other differences remain.
% Left to the data: the response of core prices to monetary policy, of lending rates to
% financial stress (only the spread must rise) and of the exchange rate to every shock.
R = {
%   shock         variable      sign   months   not in
    "Demand"      "IP"           +1    [0 6]    []
    "Demand"      "Core"         +1    [6 12]   []
    "Demand"      "Y1"           +1    [0 3]    elb        % systematic response of rates

    "Supply"      "Brent"        +1    [0 1]    []         % adverse energy shock
    "Supply"      "IP"           -1     6       []
    "Supply"      "Core"         +1     12      []

    "Monetary"    "IP"            0     0       []         % tightening
    "Monetary"    "Core"          0     0       []
    "Monetary"    "Y1"           +1    [0 1]    []
    "Monetary"    "Lending"      +1     3       []
    "Monetary"    "Brent"        -1     0       []
    "Monetary"    "IP"           -1    [6 12]   []

    "Financial"   "IP"            0     0       []         % rise in financial stress
    "Financial"   "Core"          0     0       []
    "Financial"   "CISS"         +1    [0 1]    []
    "Financial"   "Y1"           -1     1       elb        % systematic response of rates
    "Financial"   "Lending-Y1"   +1     1       []
    "Financial"   "IP"           -1     6       []
    "Financial"   "Core"         -1     12      []
    };
R = cell2table(R, 'VariableNames', {'shock','variable','sign','months','not_in'});
end