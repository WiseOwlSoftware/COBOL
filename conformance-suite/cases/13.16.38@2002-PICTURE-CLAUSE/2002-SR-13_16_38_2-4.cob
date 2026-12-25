      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-4
      *> rules: [2002-SR-13.16.38.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-13_16_38_2-4-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.2 SR4: "The maximum number of characters
      *> allowed in character-string-1 is 50". The marked one has 51.
      *> Fails if the program is accepted with no diagnostic at the
      *> marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL50F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
