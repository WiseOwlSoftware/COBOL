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
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CGRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY P
           MOVE "XYZ123" TO P
           EXIT METHOD.
       END METHOD SHOW.
       END FACTORY.
       END CLASS CGRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 G1 PIC X(3) VALUE "ABC".
          05 G2 PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
           INVOKE CGRP "SHOW" USING BY REFERENCE GRP
           DISPLAY G1
           DISPLAY G2
           STOP RUN.
       END PROGRAM MAINP.
