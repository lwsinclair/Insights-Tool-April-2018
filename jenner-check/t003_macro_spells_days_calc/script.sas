/* Derived from the %spells_days_calc macro in
   "Create data for Insights - Children and youth/STAND_macro_new.sas"
   (Analytics and Insights Team, NZ Treasury). The macro definition is reproduced
   verbatim; this bundle drives it with a small sample of benefit spells against a
   fixed calendar-year window so the four within-window day-counting cases (spell
   starting before / during the window and ending during / after it) are all
   exercised, including the optional gross-earnings accumulation. */

%macro spells_days_calc(startdate,enddate,start_window,end_window,fileout,gross_daily_amt) ;

	* if inside the window ;
	if (&startdate <= &end_window   and &enddate >= &start_window ) then do;
		* calculate the spell days based on the various start and end dates and the appropriate window ;
		if &startdate <= &start_window and  (&enddate < &end_window)     then days = &enddate    - &start_window +1 ; *starts before or on begining of window & ends during but before end of window ;
		if &startdate <= &start_window and  (&end_window  <= &enddate )  then days = &end_window - &start_window +1 ;	*starts before or on begining of window & ends at or after end of window ;
		if (&start_window < &startdate ) 	and  (&enddate < &end_window)  then days = &enddate    - &startdate +1 ; *starts during window & ends during but before end of window ;
		if (&start_window < &startdate ) 	and  (&end_window <=	&enddate) then days = &end_window - &startdate +1 ; *starts during window & ends at or after end of window ;
		%if &gross_daily_amt ne     %then gross_earnings_amt = days * &gross_daily_amt ; ;
		output &fileout;
	end;
%mend ;

/* ---- caller: count days of each spell falling inside calendar 2016 ---- */
data spells;
	input snz_uid startdate :date9. enddate :date9. daily_rate;
	format startdate enddate date9.;
	datalines;
1 01NOV2015 15FEB2016 50
2 10MAR2016 20MAY2016 60
3 01DEC2016 15FEB2017 45
4 01JUL2016 31AUG2016 0
5 01JAN2015 31DEC2015 70
;
run;

data spell_days;
	set spells;
	start_window = "01JAN2016"d;
	end_window   = "31DEC2016"d;
	format start_window end_window date9.;
	days = 0;
	%spells_days_calc(startdate, enddate, start_window, end_window, spell_days, daily_rate);
run;

proc print data=spell_days noobs;
	var snz_uid startdate enddate days gross_earnings_amt;
	format startdate enddate date9.;
	title 'Days of each spell falling within calendar 2016 (spells_days_calc macro)';
run;

proc means data=spell_days sum n;
	var days gross_earnings_amt;
	title 'Total in-window days and gross earnings';
run;
