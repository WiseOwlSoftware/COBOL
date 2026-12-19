      *>--- conformance-case
      *> id: FMT-12_4_5_8_2
      *> rules: [FMT-12.4.5.8.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.8.2 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           DISPLAY WS-FS
           MOVE "ABCDEFGHIJ" TO F1-REC
           WRITE F1-REC
           DISPLAY WS-FS
           CLOSE F1
           DISPLAY WS-FS
           OPEN INPUT F1
           DISPLAY WS-FS
           READ F1
               AT END DISPLAY "UNEXPECTED END"
           END-READ
           DISPLAY WS-FS
           DISPLAY F1-REC
           READ F1
               AT END DISPLAY WS-FS
           END-READ
           CLOSE F1
           DISPLAY WS-FS
           STOP RUN.
