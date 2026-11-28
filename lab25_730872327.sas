proc printto log='/home/u64573231/BIOS511/Logs/lab25_730872327.log' new;
run;

/****************************************************************************
*
* Project : BIOS 511 Course
*
* Program name : lab25_730872327.sas
*
* Author : Keaton Matthew Sinor
*
* Date created : 2026-11-25
*
* Purpose : The goal of this program is to practice using macro programs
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

ods pdf file='/home/u64573231/BIOS511/Output/lab25_730872327.pdf';

/* Creates shortcut for my data*/
LIBNAME datapath '/home/u64573231/BIOS511/Data';
RUN;

/* Creates a macro variable containing today's date */
%LET today = %SYSFUNC(TODAY(), DATE9.);

/* Uses today's date as the first title */
TITLE1 "&today.";

/* Creates macro variables giving us data set names and variables*/
%LET list = depression prostate primary_biliary_cirrhosis;
%LET vars = treatmentrecommended*acuteillness stage*treatment
spiders*drug;


/* USes these macro variables in macro program for each data set*/
%MACRO frq;
TITLE2 "Distribution of &cross";
PROC FREQ DATA=datapath.&ds;
TABLES &cross;
RUN;
%MEND frq;
%LET ds = %SCAN(&list, 1);
%LET cross = %SCAN(&vars, 1, %STR( ));
%FRQ;
%LET ds = %SCAN(&list, 2);
%LET cross = %SCAN(&vars, 2, %STR( ));
%FRQ;
%LET ds = %SCAN(&list, 3);
%LET cross = %SCAN(&vars, 3, %STR( ));
%FRQ;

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

/* Creates a macro to generate reports for all five vital signs */
%MACRO vitalreports;

   %DO i = 1 %TO 5;

      TITLE2 "&&vsname&i";

      PROC REPORT DATA=datapath.vs;
         WHERE VSTESTCD = "&&vstest&i";
         COLUMN VISITNUM VISIT VSSTRESN;
         DEFINE VISITNUM / GROUP NOPRINT;
         DEFINE VISIT / GROUP;
         DEFINE VSSTRESN / ANALYSIS MEAN 'Result';
      RUN;

   %END;

%MEND vitalreports;

/* Executes the macro */
%VITALREPORTS;

ods _all_ close;
proc printto; run;