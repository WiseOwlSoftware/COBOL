      *>--- conformance-case
      *> id: SR-14_9_51_3-8
      *> rules: [SR-14.9.51.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.3 SR8 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "WRTFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUTF.
       01 OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-DATA.
          05 WS-A PIC X(5) VALUE "HELLO".
          05 WS-B PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUTF
           WRITE FILE OUTF FROM WS-DATA
           CLOSE OUTF
           OPEN INPUT OUTF
           READ OUTF
              AT END DISPLAY "EOF"
              NOT AT END DISPLAY OUT-REC
           END-READ
           READ OUTF
              AT END DISPLAY "EOF"
              NOT AT END DISPLAY OUT-REC
           END-READ
           CLOSE OUTF
           STOP RUN.
