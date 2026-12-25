      *>--- conformance-case
      *> id: pb5924-index-name-qualified-set-85
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the qualifier stands in
      *>    the marked line"}
      *> control: pb5924-index-name-qualified-set-85-control
      *>---
      *> §1985:X.1.3.8.3 p1: "Index-names cannot be qualified."
      *> The marked line qualifies the index-name IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  TBL OCCURS 3 TIMES INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO GRP.
<<         SET IX OF TBL TO 2.
           DISPLAY TBL (IX).
           STOP RUN.
