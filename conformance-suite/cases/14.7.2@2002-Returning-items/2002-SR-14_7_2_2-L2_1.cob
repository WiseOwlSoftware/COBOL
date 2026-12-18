      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L2_1
      *> rules: [2002-SR-14.7.2.2-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL2.1 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "L".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC L99.99.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "M".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC M99.99.
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE 12.5 TO LS-R
           GOBACK.
       END PROGRAM SUBP.
