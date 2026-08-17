/* jenner-check bundle: lionsSelection.sas, league-performance derivation
 *
 * lionsSelection.sas turns each player's domestic-league leaderboard
 * standing into a single "league_perf" score: PROC RANK (descending,
 * ties=dense) ranks players on 7 stats (Most_Tries, Turnovers_Won,
 * Most_Points, Metres_Gained, Clean_Breaks, Most_Tackles,
 * Defenders_Beaten), then a DATA step inverts every top-10 rank to 1/rank
 * (so 1st place scores 1.0, 10th scores 0.1, everyone else scores 0) and
 * sums the seven inverse ranks into one composite league_perf figure —
 * this is the Premiership half of the calculation (lines 239-330), applied
 * unmodified below to six mock Premiership leaderboard rows built from the
 * same 7 stat columns and the "binary flag for appearing in top 10" +
 * "inverse rank in top 10" pattern the original DATA step uses.
 */

data premstats_in;
	length player $20;
	input player $20. Most_Tries Turnovers_Won Most_Points Metres_Gained Clean_Breaks Most_Tackles Defenders_Beaten;
	datalines;
Owen Farrell         3   .   145   .    .    .    .
Maro Itoje           .   9    .   612   14  201   .
Sam Simmonds        11   .    .    .   22    .    9
Elliot Daly          6   .    72  580    .    .   18
Jamie George          .   .    .    .    .   240    .
Chris Harris          .  15    .    .   .     .    22
;
run;

proc rank data=premstats_in out=premstats_ranks descending ties=dense;
	var Most_Tries Turnovers_Won Most_Points Metres_Gained Clean_Breaks
		Most_Tackles Defenders_Beaten;
	ranks Most_Tries_R Turnovers_Won_R Most_Points_R Metres_Gained_R
		Clean_Breaks_R Most_Tackles_R Defenders_Beaten_R;
run;

data premstats_maths;
	set premstats_ranks;
	*Binary flag for appearing in top 10;

	if Most_Tries ne . then
		Most_Tries_F=1;
	else
		Most_Tries_F=0;

	if Turnovers_Won ne . then
		Turnovers_Won_F=1;
	else
		Turnovers_Won_F=0;

	if Most_Points ne . then
		Most_Points_F=1;
	else
		Most_Points_F=0;

	if Metres_Gained ne . then
		Metres_Gained_F=1;
	else
		Metres_Gained_F=0;

	if Clean_Breaks ne . then
		Clean_Breaks_F=1;
	else
		Clean_Breaks_F=0;

	if Most_Tackles ne . then
		Most_Tackles_F=1;
	else
		Most_Tackles_F=0;

	if Defenders_Beaten ne . then
		Defenders_Beaten_F=1;
	else
		Defenders_Beaten_F=0;
	* inverse rank in top 10;

	if Most_Tries_R ne . then
		Most_Tries_M=1/Most_Tries_R;
	else
		Most_Tries_M=0;

	if Turnovers_Won_R ne . then
		Turnovers_Won_M=1/Turnovers_Won_R;
	else
		Turnovers_Won_M=0;

	if Most_Points_R ne . then
		Most_Points_M=1/Most_Points_R;
	else
		Most_Points_M=0;

	if Metres_Gained_R ne . then
		Metres_Gained_M=1/Metres_Gained_R;
	else
		Metres_Gained_M=0;

	if Clean_Breaks_R ne . then
		Clean_Breaks_M=1/Clean_Breaks_R;
	else
		Clean_Breaks_M=0;

	if Most_Tackles_R ne . then
		Most_Tackles_M=1/Most_Tackles_R;
	else
		Most_Tackles_M=0;

	if Defenders_Beaten_R ne . then
		Defenders_Beaten_M=1/Defenders_Beaten_R;
	else
		Defenders_Beaten_M=0;
	*Derive sum inverse rank metric for top 10 of league.;
	league_perf=sum(Most_Tries_M, Turnovers_Won_M, Most_Points_M, Metres_Gained_M,
		Clean_Breaks_M, Most_Tackles_M, Defenders_Beaten_M);
	keep player league_perf;
run;

proc sort data=premstats_maths;
	by descending league_perf;
run;

proc print data=premstats_maths noobs;
	title 'Premiership League Performance Composite Score';
run;
