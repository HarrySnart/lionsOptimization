/* jenner-check bundle: lionsSelection.sas, Six Nations tournament-count check
 *
 * lionsSelection.sas scrapes three Six Nations tournament years
 * (stats2021/stats2020/stats2019), strips an unbreakable-space character
 * SAS picks up from the web data ('C2A0'x, a literal hex compress a
 * teammate would recognise instantly if they've ever cleaned scraped HTML),
 * stacks the three years, then PROC SQL + PROC FREQ counts how many of the
 * 36 touring squad's Six Nations regulars actually appear in all three
 * seasons ("only 7 / 36 don't feature in all 3. not an exact science just
 * use mean" — the author's own comment at line 434) before averaging their
 * per-90 stats across whichever seasons they do have.
 *
 * Below is that exact compress()/stack/PROC SQL COUNT/PROC FREQ sequence
 * (adapted from lines 397-432), run against a small mock 3-season stats
 * table using six of the repo's actual touring squad names, with the
 * unbreakable-space artifact reproduced on one row exactly as the scraped
 * source data has it.
 */

data stats2021;
	length player $30;
	input player $30. MP T;
	datalines;
Owen Farrell                  5 2
Finn Russell                  4 3
Maro Itoje                    5 0
Alun Wyn Jones                5 0
Tadhg Furlong                 4 0
Jamie George                  3 0
;
run;

data stats2020;
	length player $30;
	infile datalines;
	input player $30. MP T;
	datalines;
Owen Farrell                  5 1
Finn Russell                  5 2
Maro Itoje                    5 1
Alun Wyn Jones                5 0
;
run;

data stats2019;
	length player $30;
	input player $30. MP T;
	datalines;
Owen Farrell                  5 3
Maro Itoje                    5 0
Alun Wyn Jones                5 1
Tadhg Furlong                 5 0
Jamie George                  4 1
;
run;

*Cleanse Web Data - remove unbreakable space character;

data stats2021;
	set stats2021;
	player=compress(player, 'C2A0'x);
run;

data stats2020;
	set stats2020;
	player=compress(player, 'C2A0'x);
run;

data stats2019;
	set stats2019;
	player=compress(player, 'C2A0'x);
run;

data stats_all;
	set stats2021 stats2020 stats2019;
run;

proc sql noprint;
	create table playerTournaments as select player, count(player) as tournaments
		from stats_all where player in ('Owen Farrell', 'Finn Russell',
		'Maro Itoje', 'Alun Wyn Jones', 'Tadhg Furlong', 'Jamie George')
		group by player;
quit;

proc freq data=playertournaments;
	tables tournaments;
	title 'Number of Six Nations Tournaments Featured In (of last 3)';
run;

proc sql noprint;
	create table sixn_stats as select player, mean(MP) as MP, mean(T) as T
		from stats_all where player in ('Owen Farrell', 'Finn Russell',
		'Maro Itoje', 'Alun Wyn Jones', 'Tadhg Furlong', 'Jamie George')
		group by player;
quit;

proc print data=sixn_stats noobs;
	title 'Mean Six Nations Stats Across Available Tournaments';
run;
