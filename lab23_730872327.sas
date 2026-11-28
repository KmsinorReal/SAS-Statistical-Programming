proc printto log='/home/u64573231/BIOS511/Logs/lab23_730872327.log' new;
run;

/****************************************************************************
*
* Project : BIOS 511 Course
*
* Program name : lab23_730872327.sas
*
* Author : Keaton Matthew Sinor
*
* Date created : 2026-11-19
*
* Purpose : This program is designed to create macro variables and 
* practice using them in code
*
*
*
* searchable reference phrase: *** [#] ***;
*
* Note: Standard header taken from :
* https://www.phusewiki.org/wiki/index.php?title=Program_Header
****************************************************************************/
%put %upcase(no)TE: Program being run by <730872327>;
options nofullstimer;

/*Creates macro variables for pid and output path*/
%LET PID = 730872327;
%LET mydata = /home/u64573231/BIOS511/Output;

ods pdf file="&mydata./lab23_&PID..pdf";

/* Creates shortcut for my data*/
LIBNAME datapath '/home/u64573231/BIOS511/Data';
RUN;

/*Creates macro variable to be used for title*/
%LET firsttitle = BIOS 511 LAB 23 Macro Variables;

/* Outputs title with a macro variable*/
TITLE1 "&firsttitle.";

/* Gives output statistics on diabetes dataset using frame as a class variable*/
PROC MEANS DATA=datapath.diabetes NOPRINT;
CLASS frame;
VAR age;
OUTPUT OUT=NewDiabetes N=n;
RUN;

/* Creates macro variables for each frame value and counts for all subjects*/
DATA _NULL_;
SET NewDiabetes;

IF _TYPE_ = 0 THEN
   CALL SYMPUTX('tots', _FREQ_);

ELSE IF frame = 'small' THEN
   CALL SYMPUTX('small', _FREQ_);

ELSE IF frame = 'medium' THEN
   CALL SYMPUTX('medium', _FREQ_);

ELSE IF frame = 'large' THEN
   CALL SYMPUTX('large', _FREQ_);
RUN;

/*Displays subject counts of each frame type*/
%PUT Small: &small;
%PUT Medium: &medium;
%PUT Large: &large;
%PUT Total Subjects: &tots;

/* Creates vertical bar chart for frame counts*/
TITLE2 "Subject Total(N=&tots)";
PROC SGPLOT DATA=datapath.diabetes;
VBAR frame / STAT=FREQ;
XAXIS LABEL='Frame Type';
YAXIS LABEL='Subject Count';
RUN;

/*Outputs a dataset that has information on character variables*/
PROC CONTENTS DATA=datapath.ae OUT=NewAE(WHERE=(TYPE=2)) NOPRINT;
RUN;

/* Sorts the variables based on the order of the variables in the original dataset*/
PROC SORT DATA=NewAE;
BY VARNUM;
RUN;

/* Creates a macro variable that contains the character variable names*/
DATA _NULL_;
SET NewAE END=last;
LENGTH charvars $32767;
RETAIN charvars;

charvars = CATX(' ', charvars, name);

IF last THEN CALL SYMPUTX('charvars', charvars);
RUN;

/* Changes the values of the macro variable to be all lowercase*/
DATA LowercaseAE;
SET datapath.AE;
ARRAY chars{*} $ &charvars;

DO i=1 TO DIM(chars);
chars{i} = LOWCASE(chars{i});
END;

DROP i;
RUN;

/* Prints five observations of character variables*/
TITLE2 'Character Variables(n=5)';
PROC PRINT DATA=LowercaseAE(OBS=5) NOOBS;
VAR &charvars;
RUN;

/* Sorts vs dataset based on vstestcd and vstest variables and gets rid of duplicate values*/
PROC SORT DATA=datapath.vs(KEEP=VSTESTCD VSTEST) OUT=NewVS NODUPKEY;
BY VSTESTCD VSTEST;
RUN;

/* Creates macro variables for each of the different vital sign tests*/
DATA _NULL_;
SET NewVS;

CALL SYMPUTX(CATS('vstest', _N_), VSTESTCD);
CALL SYMPUTX(CATS('vsname', _N_), VSTEST);
RUN;

/*Creates a report for the first vital sign test*/
TITLE2 "&vsname1";
PROC REPORT DATA=datapath.vs;
WHERE VSTESTCD = "&vstest1";

COLUMN VISITNUM VISIT VSSTRESN;

DEFINE VISITNUM / GROUP NOPRINT;
DEFINE VISIT / GROUP;
DEFINE VSSTRESN / ANALYSIS MEAN 'Result';

RUN;

/*Creates a report for the second vital sign test*/
TITLE2 "&vsname2";
PROC REPORT DATA=datapath.vs;
WHERE VSTESTCD = "&vstest2";

COLUMN VISITNUM VISIT VSSTRESN;

DEFINE VISITNUM / GROUP NOPRINT;
DEFINE VISIT / GROUP;
DEFINE VSSTRESN / ANALYSIS MEAN 'Result';

RUN;

/*Creates a report for the third vital sign test*/
TITLE2 "&vsname3";
PROC REPORT DATA=datapath.vs;
WHERE VSTESTCD = "&vstest3";

COLUMN VISITNUM VISIT VSSTRESN;

DEFINE VISITNUM / GROUP NOPRINT;
DEFINE VISIT / GROUP;
DEFINE VSSTRESN / ANALYSIS MEAN 'Result';

RUN;

/*Creates a report for the fourth vital sign test*/
TITLE2 "&vsname4";
PROC REPORT DATA=datapath.vs;
WHERE VSTESTCD = "&vstest4";

COLUMN VISITNUM VISIT VSSTRESN;

DEFINE VISITNUM / GROUP NOPRINT;
DEFINE VISIT / GROUP;
DEFINE VSSTRESN / ANALYSIS MEAN 'Result';

RUN;

/*Creates a report for the fifth vital sign test*/
TITLE2 "&vsname5";
PROC REPORT DATA=datapath.vs;
WHERE VSTESTCD = "&vstest5";

COLUMN VISITNUM VISIT VSSTRESN;

DEFINE VISITNUM / GROUP NOPRINT;
DEFINE VISIT / GROUP;
DEFINE VSSTRESN / ANALYSIS MEAN 'Result';

RUN;

ods _all_ close;
proc printto; run;