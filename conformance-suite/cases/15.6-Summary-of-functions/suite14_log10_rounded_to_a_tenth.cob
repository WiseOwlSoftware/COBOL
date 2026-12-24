      *>--- conformance-case
      *> id: suite14_log10_rounded_to_a_tenth
      *> rules: [RV-15.6-T21.50, 2014-RV-15.6-T22.46,
      *>    2002-RV-15.5-T22.39]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.6 Table 22 row 46: "Logarithm to base 10 of argument"
      *> The logarithm to base 10 of 1000 is 3 and of 0.01 is -2. The
      *> function returns an approximation, and rounding to a tenth
      *> gives the same digits for every close one. The natural
      *> logarithms are 6.9 and -4.6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1L281FW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E ROUNDED = FUNCTION LOG10(1000)
           DISPLAY E
           COMPUTE E ROUNDED = FUNCTION LOG10(0.01)
           DISPLAY E
           STOP RUN.
