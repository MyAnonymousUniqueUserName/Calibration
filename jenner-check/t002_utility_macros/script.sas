%macro Nobs(dataIn);
/*Returns the number of observations in a dataset*/
	%local dataid nobs rc;
	%let nobs=0;
	%if (&dataIn ne ) %then %do;
		%let dataid=%sysfunc(open(&dataIn));
		%let nobs=%sysfunc(attrn(&dataid,nobs));
		%let rc=%sysfunc(close(&dataid));
	%end;
	&nobs 
%mend Nobs;

%macro saveOptions();
	/*save some common options*/
	%local notes mprint symbolgen source options;
	%let notes = %sysfunc(getoption(Notes));
	%let mprint = %sysfunc(getoption(mprint));
	%let symbolgen = %sysfunc(getoption(Symbolgen));
	%let source = %sysfunc(getoption(source));

	%let options = &notes &mprint &symbolgen &source;
	&options;
%mend saveOptions;

%macro Time(from);
/*returns the current time  or if input provided: 
returns the elaspsed time from the input time */
	%local dataTime now time;
	%let datetime = %sysfunc( datetime() );
	%let now=%sysfunc( timepart(&datetime) );

	%if (&from ne ) %then %do;
		%let timefrom = %sysfunc(inputn(&from,time9.));
		%if %sysevalf(&now<&timefrom) %then %do;
			%let time =  %sysevalf(86400-&timefrom,ceil);
			%let time = %sysevalf(&time + %sysevalf(&now,ceil));
		%end;
		%else %do;
			%let time = %sysevalf(&now-&timefrom,ceil);
		%end;
		%let time = %sysfunc(putn(&time,time9.));
	%end;
	%else %do;
		%let time = &now;
		%let time = %sysfunc(putn(&time,time9.));
	%end;
	&time
%mend Time;

%macro VarLen(data,Var);
/* yields the length of a dataset s variable*/
	%local dataid varnum varLen rc var;
	%let dataid=%sysfunc(open(&data));
	%let varnum=%sysfunc(varnum(&dataId,&var));
	%let varLen=%sysfunc(varLen(&dataId,&varNum));
	%let rc = %sysfunc(close(&dataId));
	
	&VarLen
%mend VarLen;

%macro VarExist(data,Var);
	/*Check if a variable exists in a data set */
	%local dataid varnum VarExist rc var;
	%let dataid=%sysfunc(open(&data));
	%let varnum=%sysfunc(varnum(&dataId,&var));
	%let VarExist = 0;
	%if &varnum gt 0 %then %do;
		%let VarExist = 1;
	%end;
	%let rc = %sysfunc(close(&dataId));
	
	&VarExist
%mend VarExist;

%macro varExist_(Data,var);
	/*Check if a set of variables exists in a data set */
	%local count DSID varexist N varnum;
	%let DSID = %sysfunc(open(&Data));
	%let n=  %sysfunc(countw(&var,%str( )));

	%let count = 1;
	%let varexist=1;
	%do %while(&count <= &N);
		%let varnum = %sysfunc(varnum(&DSID, %scan(&var,&count)));
		%if &varnum eq 0 %then %do;
			%let varexist=0;
		%end;
		%let count = %eval(&count + 1);
	%end;
	
	%let DSID = %sysfunc(close(&DSID));
	&varexist 
%mend varExist_;

%macro varType(data,var);
	/*return a list of types for the variables of a Data set*/
	%local id nvar types rc N i varnum n;
	%let id= %sysfunc(open(&data));

	%if (&var eq) %then %do;
		%let nvar=%sysfunc(attrn(&id,nvars));
		%let types=;
		%do i = 1 %to &nvar;
			%let types= &types %sysfunc(varType(&id,&i));
		%end;
	%end;
	%else %do;
		%let n=  %sysfunc(countw(&var,%str( )));
		%let types=;
		%do i = 1 %to &n;
			%let varnum = %sysfunc(varnum(&id,%scan(&var,&i)));
			%let types= &types %sysfunc(varType(&id,&varnum));
		%end;
	%end;

	%let rc= %sysfunc(close(&id));
	&types
%mend varType;

%macro varNames(data,var,start=1);
	/*return a list of names for the variables of a Data set*/
	%local id nvar names rc N i varnum n;
	%let id= %sysfunc(open(&data));

	%if (&var eq) %then %do;
		%let nvar=%sysfunc(attrn(&id,nvars));
		%let names=;
		%do i = &start %to &nvar;
			%let names= &names %sysfunc(varName(&id,&i));
		%end;
	%end;

	%let rc= %sysfunc(close(&id));
	&names
%mend varNames;

/* --- jenner-check driver: exercises the repo's diagnostic/introspection
   helper macros (Nobs, varType, varNames, VarExist, VarLen, varExist_)
   used internally by %Calibration -- against sashelp.class, a stable
   built-in SAS dataset, so this bundle needs no external or fabricated
   data files. */

data class;
	set sashelp.class;
run;

%put NOBS_CLASS=[%Nobs(class)];
%put VARTYPE_ALL=[%varType(data=class)];
%put VARNAMES_ALL=[%varNames(data=class)];
%put VAREXIST_NAME=[%VarExist(class,Name)];
%put VAREXIST_FOO=[%VarExist(class,Foo)];
%put VARLEN_NAME=[%VarLen(class,Name)];
%put VAREXIST_MULTI_OK=[%varExist_(class,Name Age Height)];
%put VAREXIST_MULTI_BAD=[%varExist_(class,Name Foo)];
