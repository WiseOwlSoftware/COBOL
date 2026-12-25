      *>--- conformance-case
      *> id: occurs-second-key-phrase-names-the-table
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>    2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-second-key-phrase-names-the-table-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR3 (§1985:VI.5.8.3 SR3 and the editions
      *> between say the same): "Subsequent specification of
      *> data-name-2 shall be subordinate to the entry containing the
      *> OCCURS clause." T is the first name of the DESCENDING phrase
      *> and the second data-name-2 of the clause, and it is the entry
      *> itself.
      *> Fails if each KEY phrase counts its first name anew.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKEY2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS K DESCENDING KEY IS T.
               10  K PIC X.
               10  J PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
