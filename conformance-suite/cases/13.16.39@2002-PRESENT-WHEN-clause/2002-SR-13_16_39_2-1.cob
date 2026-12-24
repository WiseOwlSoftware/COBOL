      *>--- conformance-case
      *> id: 2002-SR-13_16_39_2-1
      *> rules: [2002-SR-13.16.39.2-1, 2014-SR-13.18.41.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.2 SR1 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR1: PRESENT WHEN shall not be specified for a
      *> strongly-typed group item or any item subordinate to one; a
      *> non-strongly-typed group may hold it; what the text leaves to
      *> the implementor, which this test does not show: The lines come
      *> from reading back a report file. How LINE PLUS 1 vertical
      *> positioning (WRITE ADVANCING) is stored in the physical file is
      *> left to the implementor, so extra or blank records may appear
      *> when it is read as plain sequential; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SW                PIC 9 VALUE 1.
       01  GRP.
           05 F1 PIC X(3) VALUE "ONE"
              PRESENT WHEN SW = 1.
           05 F2 PIC X(3) VALUE "TWO"
              PRESENT WHEN SW = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY GRP
           STOP RUN.
