      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-9
      *> rules: [2002-SR-14.8.36.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR9 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR9:
      *> first data-name-1 ASCENDING, at the same bytes as the prime
      *> record key. But SRT-KEY is PIC X, so its order reads the native
      *> sequence unless STANDARD-1 is the program sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTIX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "SRTWK".
           SELECT IXF ASSIGN TO "IXFDAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05 SRT-KEY  PIC X(3).
           05 SRT-DATA PIC X(5).
       FD  IXF.
       01  IX-REC.
           05 IX-KEY   PIC X(3).
           05 IX-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS LOAD-PARA
               GIVING IXF
           OPEN INPUT IXF
           PERFORM UNTIL WS-EOF = "Y"
               READ IXF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY IX-REC
               END-READ
           END-PERFORM
           CLOSE IXF
           STOP RUN.
       LOAD-PARA.
           MOVE "CCCCHARL" TO SRT-REC
           RELEASE SRT-REC
           MOVE "AAAALPHA" TO SRT-REC
           RELEASE SRT-REC
           MOVE "BBBBRAVO" TO SRT-REC
           RELEASE SRT-REC.
