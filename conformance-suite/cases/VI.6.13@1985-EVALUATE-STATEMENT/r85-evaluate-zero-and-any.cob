      *>--- conformance-case
      *> id: r85-evaluate-zero-and-any
      *> rules: [1985-GR-VI.6.13.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.4 GR1b: "If literal-3, literal-5, is the
      *> figurative constant ZERO, it is assigned the class of the
      *> corresponding selection subject."
      *> For the alphanumeric X, ZERO is nonnumeric and has the size of
      *> X, "000": it is equal to "000" and not to "0" with two spaces,
      *> to which a numeric 0 would be equal (§1985:VI.6.3.1.1.2 rule
      *> 1). For the numeric N, ZERO is the value 0.
      *> GR1f: "Any selection object specified by the word ANY is not
      *> further evaluated.": ANY is satisfied by each subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVZA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3).
       01  N PIC 9V9.
       PROCEDURE DIVISION.
       P1.
           MOVE "000" TO X.
           MOVE 0 TO N.
           PERFORM E1.
           MOVE "0  " TO X.
           PERFORM E1.
           MOVE 0.5 TO N.
           PERFORM E1.
           STOP RUN.
       E1.
           EVALUATE X ALSO N
               WHEN ZERO ALSO ZERO DISPLAY "X ZERO, N ZERO"
               WHEN ANY ALSO ZERO DISPLAY "X ANY, N ZERO"
               WHEN ANY ALSO ANY DISPLAY "X ANY, N ANY"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
