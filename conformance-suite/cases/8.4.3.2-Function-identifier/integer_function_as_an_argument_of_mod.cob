      *>--- conformance-case
      *> id: integer_function_as_an_argument_of_mod
      *> rules: [SR-8.4.3.2.3-11, 2014-SR-8.4.2.2.2-11,
      *>    2002-SR-8.4.2.2.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-RV-15_39-T1_4, 2002-RV-15_46-T1_4-refuse
      *> and rv_smallest_algebraic_is_no_integer_operand: INTEGER is an
      *> integer function, so it may be argument-1 of MOD
      *> (§2023:8.4.3.2.3 SR11). INTEGER of 9.5 is 9, and 9 modulo 7
      *> is 2. Fails if every function is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODINTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9V9 VALUE 9.5.
       01 R PIC 9(6).
       01 RE PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (V) 7)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
