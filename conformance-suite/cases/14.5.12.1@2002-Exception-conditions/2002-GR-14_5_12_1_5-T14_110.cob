      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_110
      *> rules: [2002-GR-14.5.12.1.5-T14.110, 2014-GR-13.18.43.3-14,
      *>    2014-GR-14.6.12.1.5-T14.121]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 110 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE
           RECORD VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  S-REC.
           05 S-KEY PIC X(5).
           05 S-REST PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT S-FILE ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "END"
           STOP RUN.
       IN-PROC.
           MOVE "ABCDEFGHIJ" TO S-REC
           MOVE 3 TO WS-LEN
           DISPLAY "BEFORE"
           RELEASE S-REC
           DISPLAY "AFTER".
       OUT-PROC.
           RETURN S-FILE AT END CONTINUE END-RETURN.
