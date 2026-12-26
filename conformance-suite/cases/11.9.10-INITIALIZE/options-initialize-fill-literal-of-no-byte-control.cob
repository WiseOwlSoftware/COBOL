      *>--- conformance-case
      *> id: options-initialize-fill-literal-of-no-byte-control
      *> rules: [SR-11.9.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of options-initialize-fill-literal-of-no-byte:
      *> the literal has one byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IY.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
