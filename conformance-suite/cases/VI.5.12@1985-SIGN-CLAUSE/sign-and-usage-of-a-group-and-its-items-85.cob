      *>--- conformance-case
      *> id: sign-and-usage-of-a-group-and-its-items-85
      *> rules: [1985-SR-VI.5.12.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sign-of-a-group-with-a-comp-item-85 and
      *> sign-of-an-item-of-a-comp-group-85: every item to which a
      *> SIGN clause applies has usage DISPLAY, K1 implicitly and L1
      *> by its group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607SGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K SIGN IS LEADING. 05 K1 PIC S9(3).
           05  K2 PIC S9(3).
       01  L USAGE DISPLAY. 05 L1 PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
