      *>--- conformance-case
      *> id: 1985-SR-X_2_2-p1
      *> rules: [1985-SR-X.2.2-p1, 1985-SR-X.2.3-p1,
      *>    1985-SR-IV.5.2-p1, 1985-SR-VI.2.2-p1, 1985-SR-IV.7.1-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_2_2-p1-control
      *>---
      *> §1985:X.2.2 p1: "are grouped into four divisions which are
      *> sequenced in the following order"
      *> §1985:X.2.3 p1: "The following gives the general format and
      *> order of presentation of the entries and statements which
      *> constitute a COBOL source program."
      *> The Environment Division follows the Data Division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ORDER".
<<     ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY W.
           STOP RUN.
