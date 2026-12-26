      *>--- conformance-case
      *> id: pb5798-if-next-sentence-with-end-if-85-control
      *> rules: [1985-SR-VI.6.16.3-3, 1985-GR-VI.6.16.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.3 SR3: "If the END-IF phrase is specified, the
      *> NEXT SENTENCE phrase must not be specified." The program
      *> without the violation; the control of
      *> pb5798-if-next-sentence-with-end-if-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = 1 NEXT SENTENCE.
           DISPLAY "DONE".
           STOP RUN.
