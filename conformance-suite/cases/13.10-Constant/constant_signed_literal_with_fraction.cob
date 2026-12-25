      *>--- conformance-case
      *> id: constant_signed_literal_with_fraction
      *> rules: [SR-13.10.3-1, 2014-SR-13.10.2-1, 2002-SR-13.9.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR1 (§2014:13.10.2 SR1, §2002:13.9.2 SR1): "If the
      *> operand of the constant entry consists of a single numeric
      *> literal, that operand is treated as a literal, not as an
      *> arithmetic-expression."
      *> -1.5 is one literal, its sign included, so KM is -1.5 and not
      *> an integer. A compiler that reads the sign as a unary operator
      *> has an arithmetic expression, whose value it truncates to an
      *> integer (§2023:13.10.4 GR4), and prints -1.00. KP is +2.5 in
      *> the same way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KSGNLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KM CONSTANT AS -1.5.
       01  KP CONSTANT AS +2.5.
       01  E  PIC -9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE KM TO E
           DISPLAY "KM=" E
           MOVE KP TO E
           DISPLAY "KP=" E
           STOP RUN.
