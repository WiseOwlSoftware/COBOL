      *>--- conformance-case
      *> id: r85-if-else-next-sentence-with-end-if
      *> rules: [1985-SR-VI.6.16.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-if-else-next-sentence-with-end-if-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.3 SR3: "If the END-IF phrase is specified, the
      *> NEXT SENTENCE phrase must not be specified." The ELSE branch
      *> is NEXT SENTENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF A = 2 DISPLAY "TWO" ELSE NEXT SENTENCE END-IF.
           DISPLAY "DONE".
           STOP RUN.
