      *>--- conformance-case
      *> id: suite14_copy_suppress_nested
      *> rules: [2014-GR-7.2.2.3-11, 2002-GR-7.1.2.3-11]
      *> accept: [2002, 2014]
      *> files: [W14OUT.cpy, W14INN.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.3 GR11: "If the REPLACING phrase is specified, the
      *> library text shall not contain a COPY statement."
      *> The library text contains a COPY statement, and the outer COPY
      *> has the SUPPRESS phrase and no REPLACING phrase. The control of
      *> the case that has both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12QC7SU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OLDV PIC X VALUE "O".
       01 NEWV PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14OUT SUPPRESS PRINTING.
           STOP RUN.
