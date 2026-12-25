      *>--- conformance-case
      *> id: pb7908-copy-replacing-constant-entry-refused-control
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> files: [PB7908W.cpy]
      *> source-format: fixed
      *>---
      *> The control of pb7908-copy-replacing-constant-entry-refused:
      *> the constant entry of the library text names the compilation
      *> variable VV, and the REPLACING phrase finds nothing to replace.
       >>DEFINE VV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7908CPK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY PB7908W REPLACING ==:V:== BY ==VV==.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
