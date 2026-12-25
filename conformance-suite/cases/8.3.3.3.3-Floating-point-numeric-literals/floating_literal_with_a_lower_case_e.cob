      *>--- conformance-case
      *> id: floating_literal_with_a_lower_case_e
      *> rules: [SR-8.3.3.3.3-1, 2014-SR-8.3.1.2.2.2-1,
      *>    2002-SR-8.3.1.2.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.3.3 SR1: "A floating-point numeric literal is
      *> formed from two fixed-point numeric literals separated by the
      *> letter 'E' without intervening spaces." Outside alphanumeric
      *> and national literals the basic letters "are treated in a
      *> case-insensitive manner" (§2023:8.1.3.2 GR3), so e is that
      *> letter: 1.5e2 is 150.
      *> Fails if only the capital letter makes the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLOWER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5e2 TO N.
           IF N = 150 DISPLAY "150" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
