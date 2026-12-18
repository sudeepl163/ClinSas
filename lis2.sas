/*****************************************************************************
* Client: Sper
* Project: COVID-19 AA 
* Protocol: 043
* Program: lis2.SAS

* Program Type: Listing

* Purpose: Sort and list abnormal values and present data into RTF file
* Usage Notes:

* SAS® Version: 9.4 (TS1M9)
* Operating System: Windows 2012

* Author: Sudeep Gowda L
* Date Created: 05 Dec 2026
* Modification History:
*****************************************************************************/

libname adam '/home/u64546487/cert/output';
data adsla;
set adam.adslm;
where saffl="Y" and (ALTBL>40 or ASTBL>40 or GLUCBL>110 or GLUCBL<70);
if ALTBL>120 then ABN_RANK=1;
else if ALTBL>40 then ABN_RANK=2;
else if missing(ALTBL) then ABN_RANK=4;
else ABN_RANK=3;
run;
proc sort data=adsla out=adsl5;by ABN_RANK descending ALTBL USUBJID;run;
ods rtf file='/home/u64546487/cert/errors/L_16_2_1_1.rtf';
title1 j=l "Listing 16.2.8: Abnormal Baseline Biochemical Values";
title2 j=c "Safety Population";
footnote1 j=l "Abnormal criteria: ALT > 40 U/L, AST > 40 U/L, or Glucose < 70 or > 110 mg/dL.";
proc print data=adsl4 label;
    var USUBJID SITEID AGE SEX TRT01A ALTBL ASTBL GLUCBL;
    label USUBJID = "Subject ID"
          SITEID  = "Site ID"
          AGE     = "Age (yrs)"
          SEX     = "Sex"
          TRT01A  = "Actual Treatment"
          ALTBL   = "Baseline ALT (U/L)"
          ASTBL   = "Baseline AST (U/L)"
          GLUCBL  = "Baseline Glucose (mg/dL)";
run;
ods listing close;
title;
run;