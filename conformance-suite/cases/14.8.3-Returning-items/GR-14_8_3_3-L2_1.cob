      *>--- conformance-case
      *> id: GR-14_8_3_3-L2_1
      *> rules: [GR-14.8.3.3-L2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 GRL2.1 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.8.3.3 GRL2.1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "Q".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AMT PIC Q99.99.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING WS-AMT
           DISPLAY "[" WS-AMT "]"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "W".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R-AMT PIC W99.99.
       PROCEDURE DIVISION RETURNING R-AMT.
           MOVE 12.5 TO R-AMT
           GOBACK.
       END PROGRAM SUBP.
