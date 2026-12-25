      *>--- conformance-case
      *> id: 2014-GR-8_5_3-2-2
      *> rules: [2014-GR-8.5.3-2, 2002-GR-8.5.3-2, GR-8.5.3.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.5.3 GR2 (Data description and representation). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM CBS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM CBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234 TO AMT OF A
           CALL CBS USING A
           STOP RUN.
       END PROGRAM CBM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF STRONG.
          05 AMT PIC 9,999.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY "[" AMT OF P "]"
           GOBACK.
       END PROGRAM CBS.
