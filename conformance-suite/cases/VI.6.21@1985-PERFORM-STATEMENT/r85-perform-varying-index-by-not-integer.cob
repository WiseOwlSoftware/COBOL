      *>--- conformance-case
      *> id: r85-perform-varying-index-by-not-integer
      *> rules: [1985-SR-VI.6.21.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR7: "If an index-name is specified in the
      *> VARYING or AFTER phrase, then:" and its item c: "The literal
      *> in the associated BY phrase must be a nonzero integer."
      *> The BY literal is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85V3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  E PIC X OCCURS 5 INDEXED BY IX.
       01  V PIC 9V9 VALUE 1.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1.
           PERFORM P1 VARYING IX FROM 1 BY 1.5
               UNTIL IX > 3.
           STOP RUN.
       P1.
           DISPLAY "P1".
