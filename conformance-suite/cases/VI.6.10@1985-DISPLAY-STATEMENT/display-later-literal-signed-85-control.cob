      *>--- conformance-case
      *> id: display-later-literal-signed-85-control
      *> rules: [1985-SR-VI.6.10.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of display-later-literal-signed-85: the second
      *> literal is an unsigned integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPLS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
           DISPLAY "A" 15.
