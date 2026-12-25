      *>--- conformance-case
      *> id: occurs-key-of-second-phrase-outside-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>     2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-key-of-second-phrase-outside-the-table-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3: "Subsequent specification of data-name-2
      *> shall be subordinate to the entry containing the OCCURS
      *> clause." S, the key of the second KEY phrase, is a sibling of
      *> the table. Fails if the first KEY phrase alone is checked, or
      *> if a later key is only compared with the subject of the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKSPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS K DESCENDING KEY IS S.
              10 K PIC X.
           05 S PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
