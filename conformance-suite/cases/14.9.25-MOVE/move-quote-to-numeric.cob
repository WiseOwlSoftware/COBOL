      *>--- conformance-case
      *> id: move-quote-to-numeric
      *> rules: [SR-14.9.25.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-quote-to-numeric-control
      *>---
      *> The leg of §2023:14.9.25.3 SR5: QUOTE moved to a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE QUOTE TO N.
           DISPLAY "DONE".
           STOP RUN.
