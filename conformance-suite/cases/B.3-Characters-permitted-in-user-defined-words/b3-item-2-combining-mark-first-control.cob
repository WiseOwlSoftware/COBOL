      *>--- conformance-case
      *> id: b3-item-2-combining-mark-first-control
      *> rules: [SR-B.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> The control of b3-item-2-combining-mark-first: the same program
      *> without the violation. The same character stands second in the
      *> word, after a letter that forms no other character with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3MARKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 B́AC PIC X VALUE "M".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
