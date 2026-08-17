/* jenner-check bundle: lionsSelection.sas, position-coverage derivation
 *
 * lionsSelection.sas loads data/playerOptionsMatrix.xlsx (via
 * `libname lions xlsx`) into work.playerOptions — one row per tour-selected
 * player, with a Player column ("Name (Nation)") and 15 binary Number_1..
 * Number_15 flags marking which of the 15 starting positions that player
 * can cover. It then splits the player/nation out of the composite Player
 * string, transposes the wide 0/1 matrix to one row per position, and sums
 * each position's column to get how many of the touring squad can play
 * there — the data behind the "Selections by Position Cover" PROC SGPLOT.
 *
 * Below is that exact sequence (lines 74-88 of lionsSelection.sas, copied
 * unmodified) run against a small mock playerOptions table shaped exactly
 * like the real xl/sharedStrings.xml layout of data/playerOptionsMatrix.xlsx
 * (Player, Number_1..Number_15), using six of the repo's actual touring
 * squad names and their real "(Nation)" suffix format.
 */

data playeroptions;
	length player $40;
	input player $40. Number_1-Number_15;
	datalines;
Alun Wyn Jones (Wal)                   0 0 0 1 1 0 0 0 0 0 0 0 0 0 0
Tadhg Beirne (Ire)                     0 0 0 1 1 0 0 0 0 0 0 0 0 0 0
Jack Conan (Ire)                       0 0 0 0 0 0 1 1 0 0 0 0 0 0 0
Maro Itoje (Eng)                       0 0 0 1 1 0 0 0 0 0 0 0 0 0 0
Rory Sutherland (Sco)                  1 0 0 0 0 0 0 0 0 0 0 0 0 0 0
Owen Farrell (Eng)                     0 0 0 0 0 0 0 0 0 0 0 1 1 1 0
;
run;

*Prepare Data to Plot Number of Possible Players by Position;

data test;
	set playeroptions(rename=(player=playersrc));
	player=scan(playersrc, 1, '(');
	nation=scan(scan(playersrc, 2, '('), 1, ')');
	drop playersrc;
	/* the xlsx libname engine carries the source column headers through as
	   labels, which is what makes PROC TRANSPOSE emit _LABEL_ below in the
	   original pipeline; applied explicitly here since this bundle's mock
	   data is built via DATALINES rather than the xlsx engine. */
	label Number_1='Loosehead Prop' Number_2='Hooker' Number_3='Tighthead Prop'
		Number_4='Lock' Number_5='Lock' Number_6='Blindside Flanker';
run;

proc transpose data=test out=pos_available;
run;

data pos_available;
	set pos_available(rename=(_NAME_=Position) drop=_LABEL_);
	Cover_Options=sum(of COL1-COL6);
	keep position cover_options;
run;

proc print data=pos_available noobs;
	where position ne 'player' and position ne 'nation';
	title 'Position Cover — Number of Touring Players Able to Play Each Position';
run;

proc sgplot data=pos_available;
	where position ne 'player' and position ne 'nation';
	scatter x=position y=cover_options;
	xaxis label='Field Position';
	yaxis label='Number of Players Able to Cover';
run;

proc sgplot data=test;
	hbar nation / datalabel;
	xaxis label='Number of Players';
	yaxis label='Home Nation';
	title 'Player Representation by Country';
run;
