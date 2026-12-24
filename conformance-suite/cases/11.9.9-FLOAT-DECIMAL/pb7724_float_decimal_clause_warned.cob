*>--- conformance-case
*> id: pb7724_float_decimal_clause_warned
*> rules: [FMT-11.9.9.2, 2014-SR-8.10-T1.22, 2014-SR-8.10-T1.26,
*>    2014-DOC-A.3-7, 2014-DOC-A.1-44, 2014-FMT-11.9.8.1,
*>    2014-SR-11.9.8.2-1, 2014-SR-11.9.8.2-2, 2014-SR-11.9.8.2-3,
*>    2014-SR-11.9.8.2-4, 2014-SR-11.9.8.2-5, 2014-SR-11.9.8.2-6]
*> accept: {from: 2014}
*> requires: [A.3-13]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724FD.
      *> The FLOAT-DECIMAL clause is processor-dependent (A.3 item 13; 2014 11.9.8, A.3 item 7),
      *> and WiseOwl COBOL accepts it without effect and warns, citing the rule of the edition in
      *> force (kb/Work PB7724).
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RUN".
           STOP RUN.
