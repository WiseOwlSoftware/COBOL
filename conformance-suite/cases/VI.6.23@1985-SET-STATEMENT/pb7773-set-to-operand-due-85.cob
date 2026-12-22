      *>--- conformance-case
      *> id: pb7773-set-to-operand-due-85
      *> rules: [1985-FMT-VI.6.23.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-FMT-VI_6_23_2
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.2 prints an index-name, an identifier or an
      *> integer after TO in Format 1, ON and OFF in Format 3 and TRUE
      *> in Format 4. FALSE, an address, an arithmetic expression and a
      *> function belong to later editions, so the message names none
      *> of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7773B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET N TO.
           STOP RUN.
