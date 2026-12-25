      *>--- conformance-case
      *> id: 2002-SR-13_16_27_2-2
      *> rules: [2002-SR-13.16.27.2-2, 2014-SR-13.18.29.2-2,
      *>    SR-13.18.29.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_27_2-2-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.2 SR2 (§2014:13.18.29.2 SR2, §2023:13.18.29.3
      *> SR2): "All elementary items subordinate to the subject of the
      *> entry shall be explicitly or implicitly described as usage bit,
      *> class and category boolean." B1 complies; B2, the second item, is
      *> boolean of usage display. A compiler that checks the first item
      *> only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
           05 B1 PIC 1 USAGE BIT.
<<         05 B2 PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
