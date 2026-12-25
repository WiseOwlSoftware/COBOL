      *>--- conformance-case
      *> id: pb5192-occurs-between-subject-and-key-1985
      *> rules: [1985-SR-VI.5.8.3-12, SR-13.18.38.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5192-occurs-after-the-keys-1985
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR12: "There must not be any entry that
      *> contains an OCCURS clause between the descriptions of the
      *> data items identified by the data-names in the KEY IS phrase
      *> and the subject of the entry." S, an elementary table that
      *> does not contain the keys, stands between the subject E and
      *> the first key. From 2002 the rule speaks only of a group
      *> that contains the key.
      *> Fails if the compiler keeps the rule of 2002 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192EL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
<<         05  E OCCURS 3 TIMES ASCENDING KEY IS KA KB.
               10  S PIC X OCCURS 2 TIMES.
               10  KA PIC 9.
               10  KB PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
