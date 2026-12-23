      *>--- conformance-case
      *> id: 2014-GR-14_2_3-8
      *> rules: [2014-GR-14.2.3-8, 2014-GR-8.6.2-p7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.3 GR8 (Procedure division structure). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.2.3-8: INVOKE and inline invocation: the
      *> formal shows changes made to the argument's storage during the
      *> activation
       IDENTIFICATION DIVISION.
       CLASS-ID. S44K8.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT PIC X(3) EXTERNAL.
       01 EXN PIC 9(3) EXTERNAL.
       01 EXG EXTERNAL.
          05 EG1 PIC X(2).
          05 EG2 PIC 9(2).
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 N PIC 9(3).
       01 NX REDEFINES N PIC X(3).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       01 R PIC X(10).
       PROCEDURE DIVISION USING A N G RETURNING R.
           MOVE "FUN" TO EXT
           MOVE 456 TO EXN
           MOVE "QR78" TO EXG
           STRING A NX G DELIMITED BY SIZE INTO R
           GOBACK.
       END METHOD M.
       END FACTORY.
       END CLASS S44K8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44I8M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S44K8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT PIC X(3) EXTERNAL.
       01 EXN PIC 9(3) EXTERNAL.
       01 EXG EXTERNAL.
          05 EG1 PIC X(2).
          05 EG2 PIC 9(2).
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE "aaa" TO EXT
           MOVE 123 TO EXN
           MOVE "ab12" TO EXG
           INVOKE S44K8 "M" USING EXT EXN EXG RETURNING W
           DISPLAY "IV " W
           MOVE "aaa" TO EXT
           MOVE 123 TO EXN
           MOVE "ab12" TO EXG
           DISPLAY "IN " S44K8 :: "M" (EXT EXN EXG)
           STOP RUN.
       END PROGRAM S44I8M.
