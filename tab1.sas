/*****************************************************************************
* Client: Sper
* Project: COVID-19 AA 
* Protocol: 043
* Program: tab1.SAS

* Program Type: Table

* Purpose: Assignment to Analysis and present data into RTF file
* Usage Notes:

* SAS® Version: 9.4 (TS1M9)
* Operating System: Windows 2012

* Author: Sudeep Gowda L
* Date Created: 06 Dec 2026
* Modification History:
*****************************************************************************/

Libname eadam xlsx '/home/u64546487/cert/programs/ADSL_demog.xlsx';

data adslx;
set eadam.ADSL (drop=bign);
if saffl="Y";
output;
trt01an=3;
trt01a='All';
output;
keep usubjid trt01a trt01an saffl;
run;

proc freq data=adslx;
tables trt01a*trt01an/nopercent out=Bign (drop=percent rename=(count=bign));
run;

proc sql;
select bign into :BIGN1 - :BIGN3 from bign;
quit;
%put &BIGN1 &BIGN2 &BIGN3;
 
data body;
set eadam.ADSL;
if saffl="Y";
output;
trt01an=3;
trt01a='All';
output;
keep usubjid trt01a trt01an height weight bmi;
run; 

proc summary data=body nway;
class trt01an trt01a;
var height;
output out=bodyasl n=_n mean=_mean median=_median std=_sd min=_min max=_max;
run;

data decimal;
set bodyasl;
N=strip(put(_n,4.));
Median=strip(put(_median,5.1));
Mean=strip(put(_mean,5.1));
Min=strip(put(_min,4.));
Max=strip(put(_max,4.));
Std=strip(put(_sd,6.2));
run;
proc transpose data=decimal out=tbody;
id trt01an;
var N Mean Median Min Max Std;
run;

data tb;
set tbody;
if _Name_='N' then od=1;
if _Name_='Mean' then od=2;
if _Name_='Std' then od=3;
if _Name_='Median' then od=4;
if _Name_='Min' then od=5;
if _Name_='Max' then od=6;
run;

proc sort data=tb out=stb;by od;run;

data repair;
_Name_='Height(cm)';
od=0;
run;
 
data mergetb (rename=(_Name_=Stat));
set repair tb;
run;

/* WEIGHT PART */

proc summary data=body nway;
class trt01an trt01a;
var weight;
output out=wbodyasl n=_n mean=_mean median=_median std=_sd min=_min max=_max;
run;

data wdecimal;
set wbodyasl;
N=strip(put(_n,4.));
Median=strip(put(_median,5.1));
Mean=strip(put(_mean,5.1));
Min=strip(put(_min,4.));
Max=strip(put(_max,4.));
Std=strip(put(_sd,6.2));
run;

proc transpose data=wdecimal out=wtbody;
id trt01an;
var N Mean Median Min Max Std;
run;

data wtb;
set wtbody;
if _Name_='N' then od=1;
if _Name_='Mean' then od=2;
if _Name_='Std' then od=3;
if _Name_='Median' then od=4;
if _Name_='Min' then od=5;
if _Name_='Max' then od=6;
run;

proc sort data=wtb out=wstb;by od;run;

data wrepair;
_Name_='Weight(cm)';
od=0;
run;
 
data wmergetb (rename=(_Name_=Stat));
set wrepair wtb;
run;

/* BMI PART */

proc summary data=body nway;
class trt01an trt01a;
var BMI;
output out=bbodyasl n=_n mean=_mean median=_median std=_sd min=_min max=_max;
run;

data bdecimal;
set bbodyasl;
N=strip(put(_n,4.));
Median=strip(put(_median,5.1));
Mean=strip(put(_mean,5.1));
Min=strip(put(_min,4.));
Max=strip(put(_max,4.));
Std=strip(put(_sd,6.2));
run;

proc transpose data=bdecimal out=btbody;
id trt01an;
var N Mean Median Min Max Std;
run;

data btb;
set btbody;
if _Name_='N' then od=1;
if _Name_='Mean' then od=2;
if _Name_='Std' then od=3;
if _Name_='Median' then od=4;
if _Name_='Min' then od=5;
if _Name_='Max' then od=6;
run;

proc sort data=btb out=bstb;by od;run;

data brepair;
_Name_='BMI';
od=0;
run;
 
data bmergetb (rename=(_Name_=Stat));
length _Name_ $ 10.;
set brepair btb;
run;

/* FINAL */

data final;
  set mergetb(in=a) wmergetb(in=b) bmergetb(in=c);
  if a then blk=1;
  else if b then blk=2;
  else if c then blk=3;
run;

options orientation=landscape;
ods rtf file='/home/u64546487/cert/errors/L_16_2_1_1.rtf';
proc report data=final split="|";
column od blk stat '1'n '2'n '3'n;
define od/order noprint;
define blk/order noprint;

define stat/display "Stat|display"
style (header)={just=L cellwidth=25%}
style (column)={just=L cellwidth=25%};

define '1'n/display "Intent-to-treat|population"
style (header)={just=L cellwidth=25%}
style (column)={just=L cellwidth=25%};

define '2'n/display "Per-Protocol|Population"
style (header)={just=L cellwidth=25%}
style (column)={just=L cellwidth=25%};

define '3'n/display "Randomisation|Population"
style (header)={just=L cellwidth=24%}
style (column)={just=L cellwidth=24%};
compute after blk;
line '';
endcomp;
run;
ODS _all_ close;