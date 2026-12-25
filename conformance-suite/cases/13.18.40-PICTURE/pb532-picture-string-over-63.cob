      *>--- conformance-case
      *> id: pb532-picture-string-over-63
      *> rules: [2014-SR-13.18.40.2-4, SR-13.18.40.3-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb532-picture-string-over-63-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR4: "The maximum number of characters
      *> allowed in character-string-1 is 63" (§2014:13.18.40.2 SR4
      *> likewise). The marked one has 64. Fails if the program is
      *> accepted with no diagnostic at the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL63F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC
<<     XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
