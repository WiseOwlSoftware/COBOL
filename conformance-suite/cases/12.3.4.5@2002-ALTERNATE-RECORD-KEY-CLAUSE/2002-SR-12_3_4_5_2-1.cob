      *>--- conformance-case
      *> id: 2002-SR-12_3_4_5_2-1
      *> rules: [2002-SR-12.3.4.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.2 SR1 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTQ.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PRIME-KEY OF IDX-REC
               ALTERNATE RECORD KEY IS ALT-KEY OF IDX-REC
                   WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  PRIME-KEY PIC X(4).
           05  ALT-KEY   PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  PRIME-KEY PIC X(4) VALUE "WS01".
           05  ALT-KEY   PIC X(4) VALUE "WS02".
       PROCEDURE DIVISION.
           OPEN OUTPUT IDX-FILE
           MOVE PRIME-KEY OF WS-REC TO PRIME-KEY OF IDX-REC
           MOVE ALT-KEY OF WS-REC TO ALT-KEY OF IDX-REC
           WRITE IDX-REC
           CLOSE IDX-FILE
           DISPLAY PRIME-KEY OF WS-REC
           DISPLAY ALT-KEY OF WS-REC
           STOP RUN.
