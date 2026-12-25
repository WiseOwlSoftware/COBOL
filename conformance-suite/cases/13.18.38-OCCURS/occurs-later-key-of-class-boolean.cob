      *>--- conformance-case
      *> id: occurs-later-key-of-class-boolean
      *> rules: [SR-13.18.38.3-8, 2014-SR-13.18.38.2-8,
      *>     2002-SR-13.16.36.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-occurs-key-class-boolean-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR8: "The KEY phrase shall not be specified
      *> for a data item of class boolean, message-tag, object, or
      *> pointer." The first key J complies, the second one, K, is of
      *> class boolean. Fails if the first key of the list alone is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKLTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS J K.
              10 K PIC 1.
              10 J PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
