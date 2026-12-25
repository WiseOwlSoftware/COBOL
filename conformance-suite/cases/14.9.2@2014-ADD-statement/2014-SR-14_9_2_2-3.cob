      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-3
      *> rules: [1985-SR-VI.6.6.3-2, 2002-SR-14.8.2.2-3,
      *>    2014-SR-14.9.2.2-3, SR-14.9.2.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_2_2-3-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 (§2014:14.9.2.2, §2002:14.8.2.2) SR3
      *> (§1985:VI.6.6.3 SR2): literal-1 and literal-2 shall be numeric
      *> literals. literal-2, after TO with GIVING, is alphanumeric. The
      *> control writes a numeric one. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS3.
      *> Refused (COBOL0844): literal-2 is an alphanumeric literal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "123".
       01 N PIC 9(3) VALUE 7.
       01 R PIC 9(4).
       01 E PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD 1 TO "5" GIVING R.
           STOP RUN.
