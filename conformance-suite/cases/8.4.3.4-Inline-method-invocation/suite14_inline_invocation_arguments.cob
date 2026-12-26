      *>--- conformance-case
      *> id: suite14_inline_invocation_arguments
      *> rules: [2002-FMT-8.4.2.4.1, 2014-FMT-8.4.2.4.1,
      *>    FMT-8.4.3.4.2, 2014-SR-8.3.2-4, SR-8.3.5-4,
      *>    2002-SR-8.3.2-7, SR-8.3.5-7, 2002-GR-9.3.4-p1,
      *>    2014-GR-9.3.4-p1, GR-9.3.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The format of an inline method invocation (§2014:8.4.2.4.1,
      *> §2002:8.4.2.4.1, §2023:8.4.3.4.2): class-name-1 or
      *> identifier-1, the operator, the method, and in the parentheses
      *> arithmetic expressions, boolean expressions, identifiers,
      *> literals and OMITTED, as many as the method has parameters.
      *> (3 + 4) * 2 is 14; 1100 B-AND 1010 is 1000. The method T of
      *> the instance returns its first argument followed by the
      *> second, or by two hyphens when the second is omitted.
       IDENTIFICATION DIVISION.
       CLASS-ID. KW41A1A23 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9(4).
       01  R PIC Z(4).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
       MAIN-P.
           COMPUTE R = A * 2.
       END METHOD TWICE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 1(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
       MAIN-P.
           MOVE A TO R.
       END METHOD BITS.
       METHOD-ID. T.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(2).
       01  B PIC X(2).
       01  R PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B RETURNING R.
       MAIN-P.
           MOVE A TO R
           IF B IS OMITTED
               MOVE "--" TO R (3:2)
           ELSE
               MOVE B TO R (3:2)
           END-IF.
       END METHOD T.
       END OBJECT.
       END CLASS KW41A1A23.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W41A1A23.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KW41A1A23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE KW41A1A23.
       01  N PIC 9 VALUE 3.
       01  B1 PIC 1(4) VALUE B"1100".
       01  B2 PIC 1(4) VALUE B"1010".
       01  X2 PIC X(2) VALUE "id".
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE KW41A1A23 "NEW" RETURNING O
           MOVE KW41A1A23 :: "TWICE" (N + 4) TO R
           DISPLAY R
           MOVE O :: "BITS" (B1 B-AND B2) TO R
           DISPLAY R
           MOVE O :: "T" (X2 "LT") TO R
           DISPLAY R
           MOVE O :: "T" ("lt" OMITTED) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM W41A1A23.
