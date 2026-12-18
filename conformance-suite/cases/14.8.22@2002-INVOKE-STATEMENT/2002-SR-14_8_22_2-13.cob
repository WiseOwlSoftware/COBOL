      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-13
      *> rules: [2002-SR-14.8.22.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR13 (INVOKE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GRPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE GRPCLS "SHOWGRP" USING BY REFERENCE WS-GRP
           DISPLAY WS-A
           STOP RUN.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       CLASS-ID. GRPCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWGRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-GRP.
          05 LS-A PIC X(3).
          05 LS-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LS-GRP.
           DISPLAY LS-A
           IF LS-OBJ = NULL
               DISPLAY "NULL"
           END-IF
           MOVE "XYZ" TO LS-A
           EXIT METHOD.
       END METHOD SHOWGRP.
       END FACTORY.
       END CLASS GRPCLS.
