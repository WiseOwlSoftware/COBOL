      *>--- conformance-case
      *> id: string-into-an-alphanumeric-edited-item-control
      *> rules: [1985-SR-VI.6.25.3-4, 2002-SR-14.8.39.2-4,
      *>    2014-SR-14.9.39.2-5, SR-14.9.43.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of string-into-an-alphanumeric-edited-item: AE is
      *> alphanumeric and not edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRAEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AE PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "AB" DELIMITED BY SIZE INTO AE.
           DISPLAY AE.
           STOP RUN.
