      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-3-legal
      *> rules: [2014-SR-14.9.4.2-3, 2014-GR-8.6.3-p10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.2 SR3 (CALL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MI PIC X(3) VALUE "kkk".
       PROCEDURE DIVISION.
       MAIN.
           CALL "SR3K" USING MI
           DISPLAY MI
           STOP RUN.
       END PROGRAM SR3M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr3k.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS PIC X(3) VALUE "www".
       LOCAL-STORAGE SECTION.
       01 LS PIC X(3) VALUE "lll".
       LINKAGE SECTION.
       01 K PIC X(3).
       PROCEDURE DIVISION USING K.
       P1.
           OPEN OUTPUT F
           MOVE "fff" TO FR
           CALL "SR3S" USING FR
           CALL "SR3S" USING WS
           CALL "SR3S" USING LS
           CALL "SR3S" USING K
           DISPLAY FR " " WS " " LS " " K
           CLOSE F
           GOBACK.
       END PROGRAM SR3K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY L
           MOVE "new" TO L
           GOBACK.
       END PROGRAM SR3S.
