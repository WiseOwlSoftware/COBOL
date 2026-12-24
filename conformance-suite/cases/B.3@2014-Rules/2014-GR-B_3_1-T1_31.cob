      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_31
      *> rules: [2014-GR-B.3.1-T1.31]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 31 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 අආඇඈඉඊඋඌඍඎඏඐඑඒඓඔඕඖකඛ PIC X(6)
           VALUE "R31-1".
       01 ගඝඞඟචඡජඣඤඥඦටඨඩඪණඬතථද PIC X(6)
           VALUE "R31-2".
       01 ධනඳපඵබභමඹයරලවශෂසහළෆ PIC X(6)
           VALUE "R31-3".
       PROCEDURE DIVISION.
           DISPLAY අආඇඈඉඊඋඌඍඎඏඐඑඒඓඔඕඖකඛ.
           DISPLAY ගඝඞඟචඡජඣඤඥඦටඨඩඪණඬතථද.
           DISPLAY ධනඳපඵබභමඹයරලවශෂසහළෆ.
           STOP RUN.
