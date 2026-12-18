      *>--- conformance-case
      *> id: 2002-GR-9_1_12-p7
      *> rules: [2002-GR-9.1.12-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 p7 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> When an I-O operation meets conditions for more than one status
      *> value (e.g. a sequential READ hitting both end of file and a
      *> record-length error), which value goes in the I-O status? The
      *> text leaves it to the implementor. Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "IOSTATF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TF
           DISPLAY "OPEN-OUT " WS-FS
           MOVE "ALPHA" TO TF-REC
           WRITE TF-REC
           DISPLAY "WRITE " WS-FS
           CLOSE TF
           DISPLAY "CLOSE " WS-FS
           OPEN INPUT TF
           DISPLAY "OPEN-IN " WS-FS
           READ TF
               AT END CONTINUE
           END-READ
           DISPLAY "READ1 " WS-FS " " TF-REC(1:5)
           READ TF
               AT END CONTINUE
           END-READ
           DISPLAY "READ2 " WS-FS
           CLOSE TF
           STOP RUN.
