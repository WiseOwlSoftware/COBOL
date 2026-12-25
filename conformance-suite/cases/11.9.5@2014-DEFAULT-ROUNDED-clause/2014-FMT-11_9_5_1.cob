      *>--- conformance-case
      *> id: 2014-FMT-11_9_5_1
      *> rules: [2014-FMT-11.9.5.1, FMT-11.9.6.2, 2014-DOC-A.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-9]
      *> source-format: fixed
      *>---
      *> §2014:11.9.5.1 (DEFAULT ROUNDED clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFMODES.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RFAF"
           CALL "RFNT"
           CALL "RFTL"
           CALL "RFPR"
           CALL "RFNA"
           CALL "RFTG"
           CALL "RFTR"
           STOP RUN.
       END PROGRAM RFMODES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFAF.
       OPTIONS.
           DEFAULT ROUNDED MODE AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.2
           MOVE A TO E
           DISPLAY "AF " E
           COMPUTE A ROUNDED = -2.2
           MOVE A TO E
           DISPLAY "AF " E
           GOBACK.
       END PROGRAM RFAF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFNT.
       OPTIONS.
           DEFAULT ROUNDED IS NEAREST-TOWARD-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.5
           MOVE A TO E
           DISPLAY "NT " E
           COMPUTE A ROUNDED = 2.6
           MOVE A TO E
           DISPLAY "NT " E
           GOBACK.
       END PROGRAM RFNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFTL.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TOWARD-LESSER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.5
           MOVE A TO E
           DISPLAY "TL " E
           COMPUTE A ROUNDED = -2.2
           MOVE A TO E
           DISPLAY "TL " E
           GOBACK.
       END PROGRAM RFTL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFPR.
       OPTIONS.
           DEFAULT ROUNDED MODE IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.5
               ON SIZE ERROR DISPLAY "PR SIZE"
               NOT ON SIZE ERROR DISPLAY "PR STORED"
           END-COMPUTE
           GOBACK.
       END PROGRAM RFPR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFNA.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.5
           MOVE A TO E
           DISPLAY "NA " E
           COMPUTE A ROUNDED = -2.5
           MOVE A TO E
           DISPLAY "NA " E
           GOBACK.
       END PROGRAM RFNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFTG.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TOWARD-GREATER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.2
           MOVE A TO E
           DISPLAY "TG " E
           COMPUTE A ROUNDED = -2.2
           MOVE A TO E
           DISPLAY "TG " E
           GOBACK.
       END PROGRAM RFTG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFTR.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE A ROUNDED = 2.9
           MOVE A TO E
           DISPLAY "TR " E
           COMPUTE A ROUNDED = -2.9
           MOVE A TO E
           DISPLAY "TR " E
           GOBACK.
       END PROGRAM RFTR.
