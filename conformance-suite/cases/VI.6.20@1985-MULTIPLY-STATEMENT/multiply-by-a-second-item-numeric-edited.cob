      *>--- conformance-case
      *> id: multiply-by-a-second-item-numeric-edited
      *> rules: [1985-SR-VI.6.20.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: multiply-by-a-numeric-edited-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR1: "Each identifier must refer to a numeric
      *> elementary item". The first identifier-2, N, is numeric; the
      *> second, ED, is numeric edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYED2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(2) VALUE 3.
       01  ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO ED.
<<         MULTIPLY N BY N ED.
           DISPLAY ED.
           STOP RUN.
