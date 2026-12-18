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

libname xadam xlsx '/home/u64546487/cert/programs/xadsl.xlsx';

%macro srt (v1=, v2=, v3=);

    data adsl0;
        set xadam.ADSL;
        if &v1;
        crm = catx('/', aeterm, aebodsys, aedecod);
    run;

    proc sql noprint;
        select count(*) into :NBR from adsl0;
    quit;
    %put &NBR;

    %if &nbr gt 0 %then %do;

        data adsln;
            set adsl0;
            retain lnt 0 p 1;
            lnt + 1;
            if lnt > 6 then do;
                p = p + 1;
                lnt = 1;
            end;
        run;

        title1 j=l "COVID-19 AA";
        title2 j=l "Protocol: 043";
        title3 j=c &v2;
        footnote j=l "/home/u64546487/clinical_sas/lis1.sas";

        options orientation=landscape;
        ods rtf file="/home/u64546487/cert/errors/&v3..rtf" style=journal;

        /* 1. Listing Report */
        proc report data=adsln split='|';
            column p usubjid crm aestdtc aeendtc aeser aeacn aerel aeout;
            define p       / order noprint;
            define usubjid / order "Subject|Number"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define crm     / display "Treatment|ongoing"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aestdtc / display "Start|date"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aeendtc / order "End|date"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aeser   / display "Severity|Treatment"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aeacn   / display "Action|Taken"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aerel   / display "Relationship"
                style(header)={just=l cellwidth=12.5%}
                style(column)={just=l cellwidth=12.5%};

            define aeout   / display "Outcome"
                style(header)={just=l cellwidth=11.5%}
                style(column)={just=l cellwidth=11.5%};

            break after p / page;
        run;

        /* 2. Bar Graph (included in the same RTF output, ordered tallest to shortest) */
        proc sgplot data=adsl0;
            vbar aebodsys / datalabel categoryorder=respdesc;
            xaxis label="System Organ Class (AEBODSYS)";
            yaxis label="Number of Records" grid;
        run;

        ods rtf close;

    %end;

    %if &nbr eq 0 %then %do;

        data z;
            text = "NO OBSERVATION";
        run;

        title1 j=l "COVID-19 AA";
        title2 j=l "Protocol: 043";
        title3 j=c &v2;
        footnote j=l "/home/u64546487/clinical_sas/lis1.sas";

        options orientation=landscape;
        ods rtf file="/home/u64546487/cert/errors/&v3..rtf" style=journal;

        proc report data=z split='|';
            column text;
            define text / order ''
                style(header)={just=c cellwidth=99%}
                style(column)={just=c cellwidth=99%};
        run;

        ods rtf close;

    %end;

%mend;

%srt(
    v1=%str(AESER="Y" and AEOUT="FATAL"),
    v2=%str("16.2.1.1 Assignment to Analysis Populations"),
    v3=%str(L_16_2_1_2)
);