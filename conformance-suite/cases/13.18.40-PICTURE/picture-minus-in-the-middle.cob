      *>--- conformance-case
      *> id: picture-minus-in-the-middle
      *> rules: [2002-SR-13.16.38.2-21, 2014-SR-13.18.40.2-22,
      *>    SR-13.18.40.3-25]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-minus-in-the-middle-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR21 (§2014:13.18.40.2 SR22, §2023:13.18.40.3
      *> SR25): "The symbol '+' or the symbol '-', when used, shall be
      *> either the leftmost or the rightmost symbol in
      *> character-string-1." A 9 stands on each side of the -.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICMIMID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 9-9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
