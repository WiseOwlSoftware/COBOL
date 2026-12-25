      *>--- conformance-case
      *> id: divide-1985-composite-of-giving-items
      *> rules: [1985-SR-VI.6.11.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: divide-1985-composite-of-giving-items-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.3 SR3: "The composite of operands, which is the
      *> hypothetical data item resulting from the superimposition of
      *> all receiving data items (except the REMAINDER data item) of
      *> a given statement aligned on their decimal points, must not
      *> contain more than 18 digits."
      *> The receiving items of a GIVING phrase: B has 18 integer
      *> places and C 1 decimal place, 19 digits. Fails if the marked
      *> line is accepted in silence, as by a compiler that measures
      *> the receivers of DIVIDE INTO without GIVING only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVCMPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(18) VALUE 0.
       01 C PIC V9 VALUE .5.
       01 D PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DIVIDE 2 INTO 10 GIVING B C.
           IF B = 5 DISPLAY "FIVE" END-IF.
           STOP RUN.
