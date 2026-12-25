      *>--- conformance-case
      *> id: SR-12_4_6_4_3-11
      *> rules: [SR-12.4.6.4.3-11, FMT-12.4.6.2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR11 (SAME clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The general format of §2023:12.4.6.2 prints a separator
      *> period after the APPLY COMMIT clause (kb/Work PB7770).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMECMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SAMECA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "SAMECB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON FILE-A FILE-B.
           SAME RECORD AREA FOR FILE-A FILE-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(5).
       FD  FILE-B.
       01  REC-B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A FILE-B
           MOVE "HELLO" TO REC-A
           DISPLAY REC-B
           MOVE "WORLD" TO REC-B
           DISPLAY REC-A
           CLOSE FILE-A FILE-B
           STOP RUN.
