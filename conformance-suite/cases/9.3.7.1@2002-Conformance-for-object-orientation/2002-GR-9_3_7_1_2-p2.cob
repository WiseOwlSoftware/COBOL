      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-p2
      *> rules: [2002-GR-9.3.7.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 p2 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: p2 governs only interface conformance: a
      *> non-strongly-typed alphanumeric group counts as an elementary
      *> alphanumeric item of the same length when one interface is
      *> checked against another; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISHOW.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD SHOW.
       END INTERFACE ISHOW.
       IDENTIFICATION DIVISION.
       CLASS-ID. CGRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ISHOW.
       IDENTIFICATION DIVISION.
       FACTORY IMPLEMENTS ISHOW.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(3).
          05 P2 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY P1
           DISPLAY P2
           MOVE "XYZ123" TO P
           EXIT METHOD.
       END METHOD SHOW.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ISHOW.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           EXIT METHOD.
       END METHOD GETME.
       END FACTORY.
       END CLASS CGRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CGRP
           INTERFACE ISHOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE ISHOW.
       01 W PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
           INVOKE CGRP "GETME" RETURNING OREF
           INVOKE OREF "SHOW" USING BY REFERENCE W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
