      *>--- conformance-case
      *> id: pb664-string-numeric-literal-control
      *> rules: [SR-14.9.43.3-1, 2002-SR-14.8.39.2-1,
      *>    2014-SR-14.9.39.2-1, 1985-SR-VI.6.25.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb664-string-numeric-literal: the literal is an
      *> alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(8) VALUE "AB CD EF".
       01 A66 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO A66
           STRING SRC DELIMITED BY "5" INTO A66
           DISPLAY "A66=[" A66 "]"
           STOP RUN.
