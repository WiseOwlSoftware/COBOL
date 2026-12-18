      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p4
      *> rules: [2002-GR-9.1.14-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which devices does the implementor specify as allowing
      *> concurrent access? And what must happen when a file opened with
      *> SHARING WITH ALL OTHER is assigned to a device that does not
      *> allow it? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRDEV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SHRDEV.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF
           MOVE "SHARED-REC" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           READ SF
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY SF-REC
           END-READ
           CLOSE SF
           STOP RUN.
