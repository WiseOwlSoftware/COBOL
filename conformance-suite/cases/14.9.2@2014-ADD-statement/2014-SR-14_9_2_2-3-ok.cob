      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-3-ok
      *> rules: [1985-SR-VI.6.6.3-2, 2002-SR-14.8.2.2-3,
      *>    2014-SR-14.9.2.2-3, SR-14.9.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_2_2-3 and of
      *> add-giving-later-literal-nonnumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS3-C.
      *> Refused (COBOL0844): literal-2 is an alphanumeric literal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "123".
       01 N PIC 9(3) VALUE 7.
       01 R PIC 9(4).
       01 E PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO 5 GIVING R.
           ADD 1 5 TO 2 GIVING R.
           STOP RUN.
