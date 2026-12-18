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

data tt;
set eadam.ADSL (drop=bign);
if saffl="Y";
if sex="M" then sexn='1';
else sexn="2";
if race="ASIAN" then racen="1";
else if race="WHITE" then racen="2";
else racen="3";
output;
trt01an=3;
trt01a='All';
output;
keep trt01a trt01an sex sexn race racen;
run;

proc freq data=tt;
tables trt01a*trt01an*sexn*sex/ nopercent out=ttc (drop=percent
rename=(count=N));
run;

data tt1;
set ttc;
length stat $ 15;
if sex="M" then Stat="Male";
if sex="F" then Stat="Female";
OD=sexn;
Mainod=1;
run;

proc freq data=tt;
tables trt01a*trt01an*racen*race/ nopercent out=ttr (drop=percent
rename=(count=N));
run;

