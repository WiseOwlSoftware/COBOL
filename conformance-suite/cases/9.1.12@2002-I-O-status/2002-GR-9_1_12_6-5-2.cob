      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-5-2
      *> rules: [2002-GR-9.1.12.6-5]
      *> accept: [2002]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.6 GR5 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12.6 GR5 (I-O status 45): a WRITE whose record no SELECT WHEN
      *> of a FORMAT/CODE-SET file selects. FC has one entry with a
      *> SELECT WHEN and no OTHER entry (§2002:13.16.13.3 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "gr91265.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FC CODE-SET IS A-EBC.
       01  REC-A SELECT WHEN IS-A.
           05 A-KEY    PIC X.
              88 IS-A  VALUE "A".
           05 A-TEXT   PIC X(3).
       01  REC-B SELECT WHEN IS-B.
           05 B-KEY    PIC X.
              88 IS-B  VALUE "B".
           05 B-TEXT   PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FC.
       D-P.
           DISPLAY "NONE=" WS-ST
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT FC
           MOVE "A" TO A-KEY
           MOVE "XYZ" TO A-TEXT
           WRITE REC-A
           DISPLAY "SEL=" WS-ST
           MOVE "Z" TO A-KEY
           WRITE REC-A
           DISPLAY "WRITTEN"
           CLOSE FC
           STOP RUN.
