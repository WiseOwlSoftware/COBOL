      *>--- conformance-case
      *> id: SR-13_18_38_3-33
      *> rules: [SR-13.18.38.3-33]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR33 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CR CONSTANT RECORD.
           05  CR-A          PIC X(3) VALUE "ABC".
           05  CR-B          PIC X(3) VALUE "DEF".
       01  DT-REC.
           05  DT-ELEM       PIC X(4)
               OCCURS DYNAMIC CAPACITY IN DT-CAP.
       PROCEDURE DIVISION.
           MOVE "WXYZ" TO DT-ELEM (1).
           DISPLAY CR-A.
           DISPLAY CR-B.
           DISPLAY DT-ELEM (1).
           STOP RUN.
