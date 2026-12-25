      *>--- conformance-case
      *> id: c13d-occurs-key-under-occurs-group
      *> rules: [SR-13.18.38.3-4, 2014-SR-13.18.38.2-4,
      *>     2002-SR-13.16.36.2-4, 1985-SR-VI.5.8.3-12]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-key-under-occurs-group-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR4: where data-name-2 is subordinate to a
      *> group that is subordinate to the entry with the OCCURS
      *> clause, that group shall not contain an OCCURS clause. The
      *> key K lies under the group G, which has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY K. 10 G OCCURS 2.
                    15 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
