      *>--- conformance-case
      *> id: 2002-GR-8_5_3-2
      *> rules: [2002-GR-8.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR2 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC ZZ,ZZ9.99.
       01 A TYPE AMT-T.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO A
           CALL "TSUB" USING A
           STOP RUN.
       END PROGRAM TMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT-T TYPEDEF PIC ZZ,ZZ9.99.
       LINKAGE SECTION.
       01 P TYPE AMT-T.
       PROCEDURE DIVISION USING P.
           DISPLAY P
           GOBACK.
       END PROGRAM TSUB.
