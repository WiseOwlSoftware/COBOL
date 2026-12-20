      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_22-legal
      *> rules: [2002-RV-15.5-T22.22]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 22 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WITH LOCATION (kb/Work PB7259): without it, whether the
      *> statement name is saved is the implementor's choice
      *> (§2002:7.2.19.3 GR5; §2002:15.27.2 RV1 gives 31 spaces when
      *> it is not), and WiseOwl saves none (B.1 item 168).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-PARA.
           IF FUNCTION EXCEPTION-STATEMENT = "DIVIDE"
              DISPLAY "STATEMENT DIVIDE"
           ELSE
              DISPLAY "OTHER STATEMENT"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DIVIDE A BY B GIVING C
           DISPLAY "NO EXCEPTION"
           STOP RUN.
