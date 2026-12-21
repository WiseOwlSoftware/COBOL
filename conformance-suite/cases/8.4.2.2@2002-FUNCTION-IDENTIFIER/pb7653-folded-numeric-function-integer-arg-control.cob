      *>--- conformance-case
      *> id: pb7653-folded-numeric-function-integer-arg-control
      *> rules: [2002-SR-8.4.2.2.2-9, 2002-RV-15.33-T1.2, 2002-RV-15.46-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.33 Table 1 row 2 and §2002:15.46 Table 1 row 2:
      *> HIGHEST-ALGEBRAIC and LOWEST-ALGEBRAIC of an argument of type
      *> integer (the unsigned integer item I PIC 9) are integer
      *> functions, so each stands where an integer argument is
      *> required (§2002:15.31.2 AR1, FACTORIAL; §2002:15.52.2 AR1,
      *> MOD). The greatest value of PIC 9 is 9 and its least is 0
      *> (§2002:15.33.3 RV1, §2002:15.46.3 RV1): FACTORIAL (9) is
      *> 362880 and MOD (0 7) is 0. A compiler that refuses an integer
      *> function here, or computes another extreme, fails. The
      *> accepted twin of the flagged test: §2002:8.4.2.2.2 SR9 bars
      *> only a numeric function where an integer is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7653C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 R PIC 9(6).
       01 D PIC X(6).
       PROCEDURE DIVISION.
           COMPUTE R =
             FUNCTION FACTORIAL (FUNCTION HIGHEST-ALGEBRAIC (I))
           MOVE R TO D
           DISPLAY D
           COMPUTE R =
             FUNCTION MOD (FUNCTION LOWEST-ALGEBRAIC (I) 7)
           MOVE R TO D
           DISPLAY D
           STOP RUN.
