      *>--- conformance-case
      *> id: set-size-of-fixed-item-control
      *> rules: [SR-14.9.39.3-33]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Control of set-size-of-fixed-item: data-name-3 is a dynamic-
      *> length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  D PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SIZE OF D TO 5
           DISPLAY "DONE".
           STOP RUN.
