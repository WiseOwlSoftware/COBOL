      *>--- conformance-case
      *> id: pb5798-if-next-sentence-with-end-if-85
      *> rules: [1985-SR-VI.6.16.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5798-if-next-sentence-with-end-if-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.3 SR3: "If the END-IF phrase is specified, the
      *> NEXT SENTENCE phrase must not be specified." The first branch
      *> is NEXT SENTENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBRF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF A = 1 NEXT SENTENCE END-IF.
           DISPLAY "DONE".
           STOP RUN.
