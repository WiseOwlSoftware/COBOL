      *>--- conformance-case
      *> id: SR-13_18_49_3-6
      *> rules: [SR-13.18.49.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR6 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.49.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEASFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "SAMEAS.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  F-REC SAME AS TMPL.
       WORKING-STORAGE SECTION.
       01  TMPL.
           05  T-A PIC X(3).
           05  T-B PIC 9(2).
       01  W-LEN PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           MOVE "ABC" TO T-A OF F-REC
           MOVE 42 TO T-B OF F-REC
           DISPLAY F-REC
           DISPLAY T-B OF F-REC
           MOVE FUNCTION LENGTH(F-REC) TO W-LEN
           DISPLAY W-LEN
           WRITE F-REC
           CLOSE OUT-FILE
           STOP RUN.
