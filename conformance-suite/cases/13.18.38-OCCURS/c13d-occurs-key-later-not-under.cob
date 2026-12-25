      *>--- conformance-case
      *> id: c13d-occurs-key-later-not-under
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>     2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-key-later-not-under-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3: a later data-name-2 shall be
      *> subordinate to the entry with the OCCURS clause. The second
      *> key is the subject of the entry itself, which is not
      *> subordinate to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS K T.
              10 K PIC X.
              10 J PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
