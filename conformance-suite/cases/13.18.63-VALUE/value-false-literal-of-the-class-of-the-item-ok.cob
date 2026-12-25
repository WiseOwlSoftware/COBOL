      *>--- conformance-case
      *> id: value-false-literal-of-the-class-of-the-item-ok
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4, SR-13.18.63.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-false-national-literal-numeric-edited and
      *> of value-false-numeric-literal-alphanumeric-group: literal-4
      *> is alphanumeric, as the item of usage display and the
      *> alphanumeric group are.
      *> SET ... TO FALSE places literal-4 in the conditional variable
      *> (§2023:14.9.39.4 GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC ZZ9 USAGE DISPLAY VALUE " 10".
           88  E-TEN VALUE " 10" WHEN SET TO FALSE " 20".
       01  G1.
           88  G-TEN VALUE "10" WHEN SET TO FALSE "20".
           05  G1-A PIC X(2) VALUE "10".
       PROCEDURE DIVISION.
       MAIN-P.
           SET E-TEN TO FALSE.
           SET G-TEN TO FALSE.
           DISPLAY "[" E1 "][" G1 "]".
           STOP RUN.
