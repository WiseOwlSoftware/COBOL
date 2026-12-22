      *>--- conformance-case
      *> id: pb7833_function_literal_names_function
      *> rules: [SR-12.3.8.3-10, 2014-SR-12.3.7.2-10,
      *>    2002-SR-12.2.7.2-10, GR-12.3.8.4-11,
      *>    2014-GR-12.3.7.3-11, 2002-GR-12.2.7.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR10 (§2014:12.3.7.2,
      *> §2002:12.2.7.2, where the literal is literal-3): "Literal-5,
      *> if specified, or function-prototype-name-1, if literal-5 is
      *> not specified, shall be one of the following" and the list is
      *> of functions. The literal "PB7833X3" is the externalized name
      *> of the function PB7833F3, a definition specified previously,
      *> so the specifier is legal, and the function activated is that
      *> one (GR11 a): LITR. (The refused twin is
      *> pb7833-function-literal-names-nothing.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7833F2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "WORD" TO R.
       END FUNCTION PB7833F2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7833F3 AS "PB7833X3".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "LITR" TO R.
       END FUNCTION PB7833F3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7833F2 AS "PB7833X3".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION PB7833F2
           STOP RUN.
       END PROGRAM PB7833M2.
