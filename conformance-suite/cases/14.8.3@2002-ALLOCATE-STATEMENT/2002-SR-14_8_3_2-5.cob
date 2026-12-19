      *>--- conformance-case
      *> id: 2002-SR-14_8_3_2-5
      *> rules: [2002-SR-14.8.3.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.2 SR5 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.58.2 SR17: 'If type-name-1 is specified, the TYPEDEF
      *> clause shall be specified for the subject of the entry.' P's
      *> own POINTER TO T-REC entry lacks TYPEDEF; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCSR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF STRONG.
          05 F1 PIC X(3).
       01 T-PTR TYPEDEF USAGE POINTER TO T-REC.
       01 W-REC TYPE T-REC BASED.
       01 P TYPE T-PTR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE W-REC INITIALIZED RETURNING P
           IF P = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "ALLOCATED"
           END-IF
           DISPLAY "[" F1 OF W-REC "]"
           MOVE "ABC" TO F1 OF W-REC
           DISPLAY "[" F1 OF W-REC "]"
           FREE P
           IF P = NULL
              DISPLAY "FREED"
           ELSE
              DISPLAY "NOT FREED"
           END-IF
           STOP RUN.
