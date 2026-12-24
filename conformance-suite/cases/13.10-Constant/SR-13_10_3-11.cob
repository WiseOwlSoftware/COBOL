      *>--- conformance-case
      *> id: SR-13_10_3-11
      *> rules: [SR-13.10.3-11]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR11 (Constant entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.10.3 SR11) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  WS-NAME         PIC X(5) VALUE "ABCDE".
       01  WS-NUM          PIC 9(3) VALUE 1.
       REPORT SECTION.
       RD  RPT-A.
       01  RPT-LINE TYPE DETAIL LINE PLUS 1.
           05  R-NAME COLUMN 1 PIC X(5) SOURCE WS-NAME.
           05  R-NUM COLUMN 10 PIC ZZ9 SOURCE WS-NUM.
       01  C-LEN-N CONSTANT AS LENGTH OF R-NAME.
       01  C-LEN-M CONSTANT AS LENGTH OF R-NUM.
       PROCEDURE DIVISION.
           DISPLAY C-LEN-N
           DISPLAY C-LEN-M
           STOP RUN.
