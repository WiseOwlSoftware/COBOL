      *>--- conformance-case
      *> id: SR-14_9_27_3-8
      *> rules: [SR-14.9.27.3-8, 2014-FMT-12.4.4.1, SR-14.9.27.3-7,
      *>    2014-FMT-14.9.26.1]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.3 SR8 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "SHRLCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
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
           MOVE "HELLOSHARE" TO TF-REC
           WRITE TF-REC
           CLOSE TF
           OPEN INPUT SHARING WITH ALL OTHER TF
           IF WS-FS (1:1) = "0"
               DISPLAY "OPEN OK"
           ELSE
               DISPLAY "OPEN FAILED"
           END-IF
           READ TF
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY TF-REC
           END-READ
           CLOSE TF
           STOP RUN.
