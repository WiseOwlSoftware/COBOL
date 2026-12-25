      *>--- conformance-case
      *> id: string-into-an-alphanumeric-edited-item-control
      *> rules: [1985-SR-VI.6.25.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of string-into-an-alphanumeric-edited-item: AE is
      *> alphanumeric and not edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRAEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AE PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO AE.
           STRING "AB" DELIMITED BY SIZE INTO AE.
           DISPLAY AE.
           STOP RUN.
