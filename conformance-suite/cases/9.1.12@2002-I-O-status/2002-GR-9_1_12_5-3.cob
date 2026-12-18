      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-3
      *> rules: [2002-GR-9.1.12.5-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.5 GR3 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How does this implementor define the external boundaries of a
      *> physical sequential file (size, record count, device limit), so
      *> that a portable WRITE can be made to exceed them and return I-O
      *> status 34? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS34.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOS34DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           DISPLAY "OPEN " WS-FS
           MOVE "RECORD-ONE" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " WS-FS
           CLOSE F
           DISPLAY "CLOSE " WS-FS
           OPEN INPUT F
           MOVE SPACES TO F-REC
           READ F
           DISPLAY "READ " WS-FS
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
