      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-4-control
      *> rules: [2002-SR-13.16.38.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_38_2-4: the same program without
      *> the violation. The character-string has 50 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL50C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
