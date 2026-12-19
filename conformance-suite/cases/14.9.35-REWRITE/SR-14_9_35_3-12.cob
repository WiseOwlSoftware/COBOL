      *>--- conformance-case
      *> id: SR-14_9_35_3-12
      *> rules: [SR-14.9.35.3-12]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR12 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-NEW.
          05 WS-A PIC X(5) VALUE "NEW01".
          05 WS-B PIC X(5) VALUE "-REWR".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "OLD-RECORD" TO F1-REC
           WRITE F1-REC
           MOVE "SECOND-REC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE FILE F1 FROM WS-NEW
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
