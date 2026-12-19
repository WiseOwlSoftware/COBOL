      *>--- conformance-case
      *> id: SR-13_18_53_3-6
      *> rules: [SR-13.18.53.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.53.3 SR6 (SOURCE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "SRCMOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IFILE ASSIGN TO "SRCMOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       FD  IFILE.
       01  IN-REC PIC X(13).
       WORKING-STORAGE SECTION.
       01  W-A PIC 9(3) VALUE 1.
       01  W-B PIC 9(3) VALUE 22.
       01  W-C PIC 9(3) VALUE 333.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN NUMBERS ARE 1 6 11 PIC 9(3)
               SOURCES ARE W-A W-B W-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RFILE
           OPEN INPUT IFILE
           READ IFILE
           DISPLAY IN-REC
           CLOSE IFILE
           STOP RUN.
