      *>--- conformance-case
      *> id: literal-closed-on-its-line
      *> rules: [SR-6.3.5-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5: a literal that is not continued is closed on its
      *> line. The control of literal-not-closed-and-not-continued.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCLOSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Q
           STOP RUN.
