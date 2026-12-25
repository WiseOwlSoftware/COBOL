      *>--- conformance-case
      *> id: all_national_and_boolean_literal_control
      *> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.3 SR2 (§2014:8.3.1.2.5.2 SR2): "Literal-1 shall
      *> be an alphanumeric, boolean, or national literal". The control
      *> of all-national-literal-zero-length and
      *> all-boolean-literal-zero-length: each literal has two
      *> characters, which repeat to the size of the receiving item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103ALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RN PIC N(4).
       01 RB PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL N"AB" TO RN
           MOVE ALL B"10" TO RB
           IF RN = N"ABAB" DISPLAY "ABAB" ELSE DISPLAY "WRONG" END-IF
           IF RB = B"1010" DISPLAY "1010" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
