      *>--- conformance-case
      *> id: r85-abbreviated-first-relation
      *> rules: [1985-SR-VI.6.3.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-abbreviated-first-relation-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3: in a consecutive sequence of relation
      *> conditions "any relation condition except the first may be
      *> abbreviated".
      *> The first relation condition omits its subject, and the second
      *> is complete. Fails if the subject of the first is taken from
      *> the second in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11ABF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       M.
<<         IF > 0 AND A < 5
               DISPLAY "T"
           ELSE
               DISPLAY "F".
           STOP RUN.
