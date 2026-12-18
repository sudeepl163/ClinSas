/*****************************************************************************
* Client: Sper
* Project: COVID-19 AA 
* Protocol: 043
* Program: lis1.SAS

* Program Type: Listing

* Purpose: Assignment to Analysis Population and present data into RTF file
* Usage Notes:

* SAS® Version: 9.4 (TS1M9)
* Operating System: Windows 2012

* Author: Sudeep Gowda L
* Date Created: 05 Dec 2026
* Modification History:
*****************************************************************************/

Libname adam '/home/u64546487/cert/output';
data adsl1;
set adam.adsl;
keep usubjid saffl ittfl pprotfl randfl;
run;

/* To see labels of the variable names */
proc sql;
select usubjid,saffl,ittfl,pprotfl,randfl from adam.adsl;
quit;
run;

/* To add page numbers */
data adsl2;
set adsl1;
retain lnt 0 p 1;
lnt+1;
if lnt>20 then do;
p=p+1;
lnt=1;
end;
run;

/* To present data into rtf file */
title1 j=l "COVID-19 AA";
title2 j=l "Protocol: 043";
title3 j=c "16.2.1.1 Assignment to Analysis Populations";
footnote j=l "/home/u64546487/clinical_sas/lis1.sas";

/* If u have a style in form of macro */
/* %include "path"; */
/* %(nameofmacro); */

options orientation=landscape;
ods rtf file='/home/u64546487/cert/errors/L_16_2_1_1.rtf';
proc report data=adsl2 split="|";
column p usubjid saffl ittfl pprotfl randfl;
define p/order noprint;
define usubjid/order "Subject|Number"
style (header)={just=L cellwidth=20%}
style (column)={just=L cellwidth=20%};

define saffl/order "Safety|Population"
style (header)={just=L cellwidth=20%}
style (column)={just=L cellwidth=20%};

define ittfl/order "Intent-to-treat|population"
style (header)={just=L cellwidth=20%}
style (column)={just=L cellwidth=20%};

define pprotfl/order "Per-Protocol|Population"
style (header)={just=L cellwidth=20%}
style (column)={just=L cellwidth=20%};

define randfl/order "Randomisation|Population"
style (header)={just=L cellwidth=19%}
style (column)={just=L cellwidth=19%};
break after p/page;
run;
ODS _all_ close;