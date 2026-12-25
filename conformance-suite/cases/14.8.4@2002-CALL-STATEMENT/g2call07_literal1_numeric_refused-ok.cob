      *>--- conformance-case
      *> id: g2call07_literal1_numeric_refused-ok
      *> rules: [2002-SR-14.8.4.2-2, 2014-SR-14.9.4.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2call07_literal1_numeric_refused: literal-1 is
      *> alphanumeric and names the contained program, so the CALL is
      *> made and the ON OVERFLOW phrase is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTNC.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G2LTNCS" ON OVERFLOW DISPLAY "OVF" END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LTNCS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           EXIT PROGRAM.
       END PROGRAM G2LTNCS.
       END PROGRAM G2LTNC.
