      *>--- conformance-case
      *> id: inspect-all-figurative-places-85-control
      *> rules: [1985-SR-VI.6.18.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of inspect-all-figurative-delimiter-85,
      *> inspect-all-figurative-replacement-85 and
      *> inspect-all-figurative-converting-from-85: the same literals
      *> without the word ALL. One A follows the Z of AABZAC; each of
      *> the three becomes X, and then Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85IAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(6) VALUE "AABZAC".
       01  T PIC X(6).
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S TALLYING N FOR ALL "A" AFTER "Z".
           MOVE N TO N-E.
           DISPLAY N-E.
           MOVE S TO T.
           INSPECT T REPLACING ALL "A" BY "X".
           DISPLAY T.
           MOVE S TO T.
           INSPECT T CONVERTING "A" TO "Q".
           DISPLAY T.
           STOP RUN.
