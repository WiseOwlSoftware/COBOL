      *>--- conformance-case
      *> id: g2002-alnum-literal-161-positions-control
      *> rules: [2002-SR-8.3.1.2.1.2-1, 1985-SR-IV.4.2.2.2.1-p1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2002-alnum-literal-161-positions:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN05-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"
               TO W
           DISPLAY "OK"
           STOP RUN.
