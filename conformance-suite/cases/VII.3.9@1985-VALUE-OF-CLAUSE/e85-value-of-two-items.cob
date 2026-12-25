      *>--- conformance-case
      *> id: e85-value-of-two-items
      *> rules: [1985-FMT-VII.3.9.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.2 (THE VALUE OF CLAUSE), the general format:
      *> VALUE OF and one or more times an implementor-name, the
      *> optional word IS and a data-name or literal. Two items follow
      *> one VALUE OF, the first with IS and the second without it. The
      *> file is written and read back. A compiler that takes one item
      *> a clause refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C36.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85C36.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD
           VALUE OF SUITE-LABEL-ITEM IS "E85C36.DAT"
               SUITE-LABEL-ITEM-2 "SUITE".
       01  F-R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ONE1" TO F-R.
           WRITE F-R.
           CLOSE F.
           MOVE SPACES TO F-R.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
