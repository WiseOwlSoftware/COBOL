      *>--- conformance-case
      *> id: r85-perform-varying-index-from-not-integer
      *> rules: [1985-SR-VI.6.21.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.21.3 SR7: "If an index-name is specified in the
      *> VARYING or AFTER phrase, then:" and its item a: "The
      *> identifier in the associated FROM and BY phrases must
      *> reference an integer data item."
      *> The FROM operand V is PIC 9V9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85V1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  E PIC X OCCURS 5 INDEXED BY IX.
       01  V PIC 9V9 VALUE 1.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1.
           PERFORM P1 VARYING IX FROM V BY 1
               UNTIL IX > 3.
           STOP RUN.
       P1.
           DISPLAY "P1".
