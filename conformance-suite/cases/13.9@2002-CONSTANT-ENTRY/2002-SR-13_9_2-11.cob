      *>--- conformance-case
      *> id: 2002-SR-13_9_2-11
      *> rules: [2002-SR-13.9.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR11 (Constant entry). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  RPT-LEN CONSTANT AS LENGTH OF RPT-GRP.
       REPORT SECTION.
       RD  RPT.
       01  RPT-LINE TYPE DETAIL LINE PLUS 1.
           05  RPT-GRP.
               10  RPT-A COLUMN 1 PIC X(3) VALUE "ABC".
               10  RPT-B COLUMN 5 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
           DISPLAY RPT-LEN
           STOP RUN.
