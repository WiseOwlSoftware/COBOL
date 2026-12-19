      *>--- conformance-case
      *> id: SR-13_18_44_3-3
      *> rules: [SR-13.18.44.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR3 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "REDEF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TF-REC.
           05  TF-X PIC X(4).
           05  TF-N REDEFINES TF-X PIC 9(4).
           05  TF-Y PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           OPEN OUTPUT TF
           MOVE "0123" TO TF-X
           MOVE "AB" TO TF-Y
           WRITE TF-REC
           CLOSE TF
           OPEN INPUT TF
           READ TF
           ADD 1 TO TF-N GIVING WS-N
           DISPLAY TF-X
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY TF-Y
           CLOSE TF
           STOP RUN.
