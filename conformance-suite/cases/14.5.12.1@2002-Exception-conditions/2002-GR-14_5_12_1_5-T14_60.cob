      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_60
      *> rules: [2002-GR-14.5.12.1.5-T14.60, 2014-GR-14.6.12.1.5-T14.71]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 60 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PNAME PIC X(8) VALUE "SUBP".
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE".
           CALL PNAME USING X.
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       PROCEDURE DIVISION USING A B.
           DISPLAY "IN SUBP".
           GOBACK.
       END PROGRAM SUBP.
