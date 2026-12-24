      *>--- conformance-case
      *> id: SR-13_18_64_3-3
      *> rules: [SR-13.18.64.3-3, DOC-A.4.11-20]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the expected line is read back from the report
      *> file through a second FD, and the report file's logical record
      *> structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.64.3 SR3 (VARYING clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYT.DAT".
           SELECT IN-FILE ASSIGN TO "VARYT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD IN-FILE RECORD CONTAINS 20 CHARACTERS.
       01 IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 TBL-VALUES VALUE "123456789".
          05 TBL PIC 9 OCCURS 9 TIMES.
       REPORT SECTION.
       RD RPT.
       01 DTL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 OCCURS 3 TIMES STEP 2
                VARYING K FROM 1 BY K
                PIC 9 SOURCE TBL(K).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY IN-REC(1:5)
           CLOSE IN-FILE
           STOP RUN.
