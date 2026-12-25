      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_7_1
      *> rules: [2002-FMT-8.8.4.1.7.1,
      *>    2014-FMT-8.8.4.1.7.1, FMT-14.9.4.2, 2002-FMT-14.8.4.1,
      *>    2014-FMT-14.9.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.7.1 (Omitted-argument condition). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> §2002:14.8.4.1: OMITTED is in CALL Format 3 only (AS
      *> program-prototype-name-1 or AS NESTED); Formats 1 and 2 USING
      *> admit only identifier-2. The test's CALL has no AS; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING BY REFERENCE WA
           CALL "SUBP" AS NESTED USING BY REFERENCE OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL LA.
           IF LA IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "PRESENT " LA
           END-IF
           IF LA IS NOT OMITTED
               DISPLAY "NOT OMITTED"
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
