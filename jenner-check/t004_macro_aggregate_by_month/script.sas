/* Derived from the %aggregate_by_month and %spells_days_calc macros in
   "Create data for Insights - Children and youth/STAND_macro_new.sas"
   (Analytics and Insights Team, NZ Treasury). Both macro definitions are
   reproduced verbatim. %aggregate_by_month walks each month of a year range,
   builds the month window with INTNX, and calls %spells_days_calc to split a
   spell into per-month day counts (and gross earnings). This bundle drives it
   over 2016 with a small sample of benefit spells. */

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

%macro aggregate_by_month(filein,fileout,first_year,last_year,gross_daily_amt=);
	data  errors &fileout (drop =  temp1 temp2 );
	set &filein;
    %* abort if startdate or enddate are missing or enddate < startdate;
	if enddate = . or startdate = .  or enddate < startdate then abort ;

	do year = &first_year to &last_year ;
 		do month=1 to 12;
			st1=input("01JAN"||put(year,z4.),date9.);
			start_window=intnx('MONTH',st1,month-1,'S');
   			end_window1  =intnx('MONTH',st1,month,'S');
			end_window  =intnx('DAY',end_window1,-1,'S');
			temp1 = put(start_window,ddmmyy8.);
			temp2 = put(end_window,ddmmyy8.);
		%spells_days_calc(startdate,enddate,start_window,end_window,&fileout,&gross_daily_amt) ;
		end;
	end ;
 run;
%mend;

/* ---- caller: split benefit spells into per-month day counts for 2016 ---- */
data benefit_spells;
	input snz_uid startdate :date9. enddate :date9. gross_daily;
	format startdate enddate date9.;
	datalines;
1 15JAN2016 10MAR2016 40
2 01JUN2016 31JUL2016 55
3 20NOV2016 05JAN2017 30
;
run;

%aggregate_by_month(benefit_spells, monthly, 2016, 2016, gross_daily_amt=gross_daily);

proc print data=monthly noobs;
	var snz_uid year month start_window end_window days gross_earnings_amt;
	format start_window end_window date9.;
	title 'Per-month in-window days for each benefit spell (aggregate_by_month macro)';
run;

proc means data=monthly sum n nway;
	class snz_uid;
	var days gross_earnings_amt;
	title 'Total in-window days and gross earnings per person, 2016';
run;
