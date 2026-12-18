      *>--- conformance-case
      *> id: 2002-GR-14_5_10-1
      *> rules: [2002-GR-14.5.10-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no error ever raised, what observable outcome inside the
      *> run unit shows the implicit CLOSE ran or USE declaratives were
      *> suppressed? Whether a close error occurs is left open. Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "IMPLCLS.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC                 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT                 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OUT-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUT-FILE.
       OUT-ERR-PARA.
           DISPLAY "DECLARATIVE EXECUTED".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           IF WS-STAT = "00"
               DISPLAY "OPEN OK"
           END-IF
           MOVE "RECORD-ONE" TO OUT-REC
           WRITE OUT-REC
           IF WS-STAT = "00"
               DISPLAY "WRITE OK"
           END-IF
           DISPLAY "STOPPING WITH FILE OPEN"
           STOP RUN.
