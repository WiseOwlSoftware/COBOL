      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-6
      *> rules: [2014-GR-13.18.62.3-6]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.3 GR6 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 S1 PIC X VALUE "Q"
          VALIDATE-STATUS "E" WHEN ERROR FOR A.
       01 S2 PIC 9 VALUE 5
          VALIDATE-STATUS 7 WHEN ERROR FOR A.
       01 S3 PIC X VALUE "Q"
          VALIDATE-STATUS "E" WHEN ERROR FOR B
          VALIDATE-STATUS "F" WHEN ERROR FOR A.
       01 S2-E PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO A B
           VALIDATE A
           MOVE S2 TO S2-E
           DISPLAY "S1=[" S1 "] S2=[" S2-E "] S3=[" S3 "]"
           IF A = 9
               VALIDATE B
           END-IF
           STOP RUN.
