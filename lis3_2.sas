/*****************************************************************************
* Client: Sper
* Project: COVID-19 AA 
* Protocol: 043
* Program: les1.SAS

* Program Type: Listing

* Purpose: Assignment to sort missing AETERM into RTF file
* Usage Notes:

* SAS® Version: 9.4 (TS1M9)
* Operating System: Windows 2012

* Author: Sudeep Gowda L
* Date Created: 05 Dec 2026
* Modification History:
*****************************************************************************/

Libname xadam xlsx '/home/u64546487/cert/programs/xadsl.xlsx';
data adsl5;
set xadam.ADSL;
if AETERM='';
keep usubjid aeterm aestdtc aeendtc aeser aeacn aerel aeout;
run;

data m;
set adsl5;
retain lnt 0 p 1;
lnt+1;
if lnt>2 then do;
p=p+1;
lnt=1;
end;
run;

title1 j=l "COVID-19 AA";
title2 j=l "Protocol: 043";
title3 j=c "16.2.1.1 Assignment to Analysis Populations";
footnote j=l "/home/u64546487/clinical_sas/lis1.sas";

options orientation=landscape;
ods rtf file='/home/u64546487/cert/errors/L_16_2_1_2.rtf' style=journal;
proc report data=m split='|';
column p usubjid aeterm aestdtc aeendtc aeser aeacn aerel aeout;
define p/order noprint; 
define p/order noprint;
define usubjid/order "Subject|Number"
style (header)={just=l cellwidth=12.5%}
style (column)={just=l cellwidth=12.5%};

define aeterm/display "Treatment|ongoin"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aestdtc/display "Start|date"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aeendtc/order "End|date"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aeser/display "Severity|Treatment"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aeacn/display "Randomisation|Population"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aerel/display "Randomisation|Population"
style (header)={just=L cellwidth=12.5%}
style (column)={just=L cellwidth=12.5%};

define aeout/display "Randomisation|Population"
style (header)={just=L cellwidth=11.5%}
style (column)={just=L cellwidth=11.5%};

break after p/page;
run;
ods listing close;
