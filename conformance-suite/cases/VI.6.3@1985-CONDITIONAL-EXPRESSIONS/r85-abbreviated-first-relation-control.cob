      *>--- conformance-case
      *> id: r85-abbreviated-first-relation-control
      *> rules: [1985-SR-VI.6.3.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3: in a consecutive sequence of relation
      *> conditions "any relation condition except the first may be
      *> abbreviated".
      *> The control of r85-abbreviated-first-relation: the second relation
      *> condition omits the subject. 1 is greater than 0 and less
      *> than 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11ABFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       M.
           IF A > 0 AND < 5
               DISPLAY "T"
           ELSE
               DISPLAY "F".
           STOP RUN.
