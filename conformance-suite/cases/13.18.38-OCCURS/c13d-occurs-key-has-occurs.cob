      *>--- conformance-case
      *> id: c13d-occurs-key-has-occurs
      *> rules: [SR-13.18.38.3-6, 2014-SR-13.18.38.2-6,
      *>     2002-SR-13.16.36.2-6, 1985-SR-VI.5.8.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-key-has-occurs-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR6: the data item named by data-name-2
      *> shall not contain an OCCURS clause unless it is the subject
      *> of the entry. The key K, subordinate to T, has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D407.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY K. 10 K PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
