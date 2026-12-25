      *>--- conformance-case
      *> id: boolean-literal-of-161-positions-control
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of boolean-literal-of-161-positions: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOL161-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 1(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"111111111111111111111111111111111111111111111"-
               "111111111111111111111111111111111111111111111"-
               "111111111111111111111111111111111111111111111"-
               "1111111111111111111111111"
               TO W.
           DISPLAY "OK".
           STOP RUN.
