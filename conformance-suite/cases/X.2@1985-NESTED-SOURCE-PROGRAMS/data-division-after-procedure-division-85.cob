      *>--- conformance-case
      *> id: data-division-after-procedure-division-85
      *> rules: [1985-SR-X.2.2-p1, 1985-SR-X.2.3-p1, 1985-SR-IV.7.1-p3, 1985-SR-IV.5.2-p1, 1985-SR-VI.2.2-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: data-division-after-procedure-division-85-control
      *>---
      *> §1985:X.2.2 p1: "are grouped into four divisions which are
      *> sequenced in the following order"
      *> §1985:X.2.3 p1: "The following gives the general format and
      *> order of presentation of the entries and statements which
      *> constitute a COBOL source program."
      *> The Data Division follows the Procedure Division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22D.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "ORDER".
           STOP RUN.
<<     DATA DIVISION.
