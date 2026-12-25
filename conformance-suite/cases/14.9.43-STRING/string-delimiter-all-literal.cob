      *>--- conformance-case
      *> id: string-delimiter-all-literal
      *> rules: [SR-14.9.43.3-2, 2014-SR-14.9.39.2-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-delimiter-all-literal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR2. Literal-2 of the marked STRING statement,
      *> the delimiter, is a figurative constant that begins with the
      *> word ALL. It stands in the second group of
      *> sending operands; the first complies. Fails if only the first
      *> DELIMITED phrase is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO WS-A
<<         STRING "CD" DELIMITED BY SIZE "AB" DELIMITED BY ALL "B"
               INTO WS-A
           END-STRING
           DISPLAY WS-A
           STOP RUN.
