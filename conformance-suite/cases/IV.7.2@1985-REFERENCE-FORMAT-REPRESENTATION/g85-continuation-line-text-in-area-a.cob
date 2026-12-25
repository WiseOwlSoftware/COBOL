      *>--- conformance-case
      *> id: g85-continuation-line-text-in-area-a
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-continuation-line-text-in-area-a-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.2.2 p2 - "Area A of a continuation line must be
      *> blank": the continuation line begins the rest of the word
      *> WS-ABC in area A. The word is the name of a data item, so
      *> nothing else is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTAREAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ABC PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
<<    -  BC.
           STOP RUN.
