      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-10
      *> rules: [2002-GR-14.8.6.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR10 (CLOSE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "CLOSEMA.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SA.
           SELECT FB ASSIGN TO "CLOSEMB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-SA PIC XX.
       01  WS-SB PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FA.
       DA-P.
           DISPLAY "A " WS-SA.
       DB SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       DB-P.
           DISPLAY "B " WS-SB.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           CLOSE FB FA
           DISPLAY "END"
           STOP RUN.
