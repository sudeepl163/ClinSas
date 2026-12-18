/*****************************************************************************
* Client: Sper
* Project: COVID-19 AA 
* Protocol: 043
* Program: TableC.SAS

* Program Type: Table

* Purpose: Assignment to make AESER and AEOUT into RTF file
* Usage Notes:

* SAS® Version: 9.4 (TS1M9)
* Operating System: Windows 2012

* Author: Sudeep Gowda L
* Date Created: 10 Dec 2026
* Modification History:
*****************************************************************************/

Libname ttadam xlsx '/home/u64546487/cert/programs/ADSL_demog.xlsx';

data comp;
set ttadam.ADSl;
if saffl='Y';
run;

proc freq data=comp;
tables trt01a*trt01an /out=freqt (rename=(count=Bign)drop=percent);
run;

data _null_;
    set Bign;
    call symputx(cats('N', trt01an), bign);
    call symputx(cats('TRT', trt01an), strip(trt01a));
run;

proc freq data=comp noprint;
    tables trt01an * sex / out=cnt_sex(rename=(count=n) drop=percent);
run;

data prep_sex;
    set cnt_sex;
    length blk_label $20 cat_label $40;
    blk_ord = 1;
    blk_label = 'Sex';
    if upcase(strip(sex)) = 'M' then do; cat_ord = 1; cat_label = 'Male'; end;
    else if upcase(strip(sex)) = 'F' then do; cat_ord = 2; cat_label = 'Female'; end;
    else do; cat_ord = 9; cat_label = propcase(sex); end;
    keep trt01an blk_ord blk_label cat_ord cat_label n;
run;

/* 2. RACE counts */
proc freq data=comp noprint;
    tables trt01an * race / out=cnt_race(rename=(count=n) drop=percent);
run;

data prep_race;
    set cnt_race;
    length blk_label $20 cat_label $40;
    blk_ord = 2;
    blk_label = 'Race';
    if upcase(strip(race)) = 'WHITE' then do; cat_ord = 1; cat_label = 'White'; end;
    else if upcase(strip(race)) = 'ASIAN' then do; cat_ord = 2; cat_label = 'Asian'; end;
    else if upcase(strip(race)) = 'BLACK OR AFRICAN AM' then do; cat_ord = 3; cat_label = 'Black or African American'; end;
    else do; cat_ord = 9; cat_label = propcase(race); end;
    keep trt01an blk_ord blk_label cat_ord cat_label n;
run;

/* 3. ETHNICITY counts */
proc freq data=comp noprint;
    tables trt01an * ethnic / out=cnt_ethnic(rename=(count=n) drop=percent);
run;

data prep_ethnic;
    set cnt_ethnic;
    length blk_label $20 cat_label $40;
    blk_ord = 3;
    blk_label = 'Ethnicity';
    if upcase(strip(ethnic)) = 'HISPANIC OR LATINO' then do; cat_ord = 1; cat_label = 'Hispanic or Latino'; end;
    else if upcase(strip(ethnic)) = 'NOT HISPANIC OR LATINO' then do; cat_ord = 2; cat_label = 'Not Hispanic or Latino'; end;
    else do; cat_ord = 9; cat_label = propcase(ethnic); end;
    keep trt01an blk_ord blk_label cat_ord cat_label n;
run;

/* 4. Combine blocks */
data all_counts;
    set prep_sex prep_race prep_ethnic;
run;

/* 5. Merge Big N, calculate %, format n (xx.x%) */
proc sort data=all_counts; by trt01an; run;
proc sort data=Bign;    by trt01an; run;

data final_calc;
    merge all_counts(in=a) Bign(in=b keep=trt01an bign);
    by trt01an;
    if a;
    pct = (n / bign) * 100;
    length npct $20;
    if n = 0 then npct = '0';
    else npct = strip(put(n, 4.)) || ' (' || strip(put(pct, 5.1)) || '%)';
run;

/* 6. Transpose to wide */
proc sort data=final_calc;
    by blk_ord blk_label cat_ord cat_label;
run;

proc print data=final_calc;by blk_ord blk_label cat_ord cat_label;run;

proc transpose data=final_calc out=final_wide(drop=_name_) prefix=trt;
    by blk_ord blk_label cat_ord cat_label;
    id trt01an;
    var npct;
run;

/* 7. Add section header rows + indent categories */
data final_table;
    set final_wide;
    by blk_ord blk_label;

    length label $45 trt1_c trt2_c $20;
    trt1_c = coalesce(trt1, '0');
    trt2_c = coalesce(trt2, '0');

    if first.blk_ord then do;
        row_ord = 0;
        label   = blk_label;
        trt1    = '';
        trt2    = '';
        output;
    end;

    row_ord = cat_ord;
    label   = '  ' || strip(cat_label);
    trt1    = trt1_c;
    trt2    = trt2_c;
    output;

    keep blk_ord row_ord label trt1 trt2;
run;

proc sort data=final_table;
    by blk_ord row_ord label;
run;

/* 8. Report */
proc report data=final_table nowd headline headskip spacing=1;
    columns blk_ord row_ord label trt1 trt2;
    define blk_ord / order noprint;
    define row_ord / order noprint;
    define label   / display "Characteristic" style(column)=[cellwidth=2.4in];
    define trt1    / display "&TRT1.|(N=&N1.)" style(column)=[cellwidth=1.6in just=center];
    define trt2    / display "&TRT2.|(N=&N2.)" style(column)=[cellwidth=1.6in just=center];
run;
