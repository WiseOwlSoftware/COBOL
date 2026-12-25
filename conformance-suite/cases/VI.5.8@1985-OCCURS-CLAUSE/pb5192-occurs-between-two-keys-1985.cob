      *>--- conformance-case
      *> id: pb5192-occurs-between-two-keys-1985
      *> rules: [1985-SR-VI.5.8.3-12]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5192-occurs-after-the-keys-1985
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR12: "There must not be any entry that
      *> contains an OCCURS clause between the descriptions of the
      *> data items identified by the data-names in the KEY IS phrase
      *> and the subject of the entry." S stands behind the first key
      *> KA, but before the second key KB, so it is between KB and
      *> the subject E.
      *> Fails if the compiler looks only at the entries before the
      *> first key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192KK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
<<         05  E OCCURS 3 TIMES ASCENDING KEY IS KA KB.
               10  KA PIC 9.
               10  S PIC X OCCURS 2 TIMES.
               10  KB PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
