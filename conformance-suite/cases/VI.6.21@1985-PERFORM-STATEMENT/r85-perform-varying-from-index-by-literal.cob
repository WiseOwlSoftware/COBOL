      *>--- conformance-case
      *> id: r85-perform-varying-from-index-by-literal
      *> rules: [1985-SR-VI.6.21.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR8: "If an index-name is specified in the
      *> FROM phrase, then:" and its item c: "The literal in the
      *> associated BY phrase must be an integer."
      *> The BY literal is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85V6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  E PIC X OCCURS 5 INDEXED BY IX.
       01  V PIC 9V9 VALUE 1.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1.
           PERFORM P1 VARYING N FROM IX BY 1.5
               UNTIL N > 3.
           STOP RUN.
       P1.
           DISPLAY "P1".
