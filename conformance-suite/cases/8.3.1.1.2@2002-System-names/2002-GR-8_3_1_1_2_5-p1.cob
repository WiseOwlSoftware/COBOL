      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_5-p1
      *> rules: [2002-GR-8.3.1.1.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.5 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which entry-convention-names must a 2002
      *> implementation define, and what observable behavior must a
      *> program show when it names one, compared with the default
      *> convention? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE " WS-VAL
           CALL "ECSUB" USING BY REFERENCE WS-VAL
           DISPLAY "AFTER " WS-VAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(3).
       PROCEDURE DIVISION USING LK-VAL.
           DISPLAY "SUB GOT CONTROL " LK-VAL
           ADD 10 TO LK-VAL
           EXIT PROGRAM.
       END PROGRAM ECSUB.
       END PROGRAM ECMAIN.
