      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-32-digits-31
      *> rules: [2014-SR-13.18.40.2-32]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR32: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L3231.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC Z(30)9 LOCALE IS US SIZE IS 45.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 42 TO A.
           DISPLAY "[" FUNCTION TRIM(A) "]".
           STOP RUN.
