      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_108
      *> rules: [2002-GR-14.5.12.1.5-T14.108]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 108 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMOPEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "SMIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTFILE ASSIGN TO "SMOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRTFILE ASSIGN TO "SMSRT.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD INFILE.
       01 IN-REC PIC X(10).
       FD OUTFILE.
       01 OUT-REC PIC X(10).
       SD SRTFILE.
       01 SRT-REC.
           05 SRT-KEY PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SM-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       SM-ERR-PARA.
           DISPLAY "SORT FILE OPEN CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE SORT"
           OPEN OUTPUT INFILE
           SORT SRTFILE ON ASCENDING KEY SRT-KEY
               USING INFILE GIVING OUTFILE
           DISPLAY "NOT REACHED"
           STOP RUN.
