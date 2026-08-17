/* jenner-check bundle: macros/weightVariables.sas, %weightVariables
 *
 * This is HarrySnart/lionsOptimization's %weightVariables macro, copied
 * unmodified from macros/weightVariables.sas. It ARRAY-multiplies the same
 * 28 Six Nations stat columns used throughout lionsSelection.sas (MP, T,
 * TA, C, P, DG, M, CA, MK, BH, PM, O, BTS, KON, TM, MT, DT, TW, TT, TC, HE,
 * PC, OPC, SPC, LW, LS, YC, RC) by a single scalar weight — the repo's
 * README/blog series describes this as a way to weight a season's stats by
 * recency before feeding them into the PROMETHEE ranking. lionsSelection.sas
 * %includes it but doesn't call it in the version currently in the repo
 * ("Unused but useful if you want to weight performance over time" per its
 * own comment) — so below is a direct caller against a small mock table
 * carrying those exact 28 columns, weighting one season's stats down to
 * 50% the way the macro is designed to.
 */

%macro weightVariables(in_data,weight,out_data);
data &out_data;
 set &in_data;
 array areverse {28} MP T TA C P DG M CA MK BH PM O BTS KON TM MT DT TW TT TC HE PC OPC SPC LW LS YC RC;
 do i=1 to 28;
 areverse[i]=areverse[i]*&weight.;
 end;
drop i;
run;
%mend;

/* --- Caller below is new: exercises %weightVariables against a mock
   sixn_stats-shaped row (one player's Six Nations tournament stats, same
   28-column layout used by lionsSelection.sas), halving the season's
   contribution the way the macro's docstring describes. --- */

data sixn_stats_2020;
	length player $20;
	input player $20. MP T TA C P DG M CA MK BH PM O BTS KON TM MT DT TW TT TC HE PC OPC SPC LW LS YC RC;
	datalines;
Owen Farrell            5 2 1 12 6 1 40 3 0 1 8 2 4 1 20 5 3 1 0 0 0 0 0 6 2 0 0
Finn Russell            4 3 2 8 2 0 38 2 1 0 6 1 3 0 18 4 2 1 1 0 0 0 1 5 1 0 0
;
run;

%weightVariables(sixn_stats_2020, 0.5, sixn_stats_2020_weighted);

proc print data=sixn_stats_2020_weighted noobs;
	title 'Six Nations 2020 Stats Weighted 50% (Older Season) via %weightVariables';
run;
