      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-4
      *> rules: [SR-13.18.49.3-4, 2002-SR-13.16.47.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.2 SR4 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs unedited numeric items
      *> (SRC-B OF DST-COPY, PIC 9(2); LEN-OUT, PIC 9(2)); each must be
      *> MOVEd to a numeric-edited item first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.49.3 SR4: the TYPE clause within SRC-REC references
      *> T-NUM, not DST-REC, to which the entry is subordinate. Fails if
      *> the clause is refused for its TYPE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NUM TYPEDEF PIC 9(2).
       01  SRC-REC.
           05  SRC-A PIC X(3).
           05  SRC-B TYPE T-NUM.
       01  DST-REC.
           05  DST-COPY SAME AS SRC-REC.
       01  ED-OUT PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO SRC-A OF DST-COPY
           MOVE 42 TO SRC-B OF DST-COPY
           DISPLAY SRC-A OF DST-COPY
           MOVE SRC-B OF DST-COPY TO ED-OUT
           DISPLAY ED-OUT
           MOVE FUNCTION LENGTH(DST-COPY) TO ED-OUT
           DISPLAY ED-OUT
           STOP RUN.
