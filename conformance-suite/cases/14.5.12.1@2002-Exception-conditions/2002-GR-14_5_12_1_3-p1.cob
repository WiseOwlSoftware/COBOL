      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-p1
      *> rules: [2002-GR-14.5.12.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.3 p1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TGT PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DECL-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       DECL-OVF-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE SPACES TO TGT
           STRING "ABCDE" DELIMITED BY SIZE INTO TGT
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-STRING
           DISPLAY TGT
           STOP RUN.
