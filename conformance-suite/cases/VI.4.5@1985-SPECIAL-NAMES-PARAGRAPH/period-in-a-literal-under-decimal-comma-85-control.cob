      *>--- conformance-case
      *> id: period-in-a-literal-under-decimal-comma-85-control
      *> rules: [1985-GR-VI.4.5.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of period-in-a-literal-under-decimal-comma-85:
      *> the comma is the decimal point of the literal and of the
      *> picture character-string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCPER8C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(5)V99.
       01  E PIC Z(4)9,99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12,5 TO N.
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.
