      *>--- conformance-case
      *> id: r85-if-else-next-sentence-with-end-if-control
      *> rules: [1985-SR-VI.6.16.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.3 SR3: "If the END-IF phrase is specified, the
      *> NEXT SENTENCE phrase must not be specified." The program
      *> without the violation; the control of
      *> r85-if-else-next-sentence-with-end-if.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = 2 DISPLAY "TWO" ELSE NEXT SENTENCE.
           DISPLAY "DONE".
           STOP RUN.
