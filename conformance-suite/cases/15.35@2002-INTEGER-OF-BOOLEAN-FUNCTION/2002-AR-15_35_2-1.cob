      *>--- conformance-case
      *> id: 2002-AR-15_35_2-1
      *> rules: [2002-AR-15.35.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.35.2 1): "Argument-1 shall be of class boolean." A
      *> boolean literal, a boolean item of usage display, one of
      *> usage bit and a boolean function are given; the value is the
      *> number their positions are in binary (§2002:15.35.3 1): 101
      *> is 5, 1100 is 12, 11111111 is 255 and 200 comes back from
      *> BOOLEAN-OF-INTEGER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOBARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BD PIC 1(4) VALUE B"1100".
       01 BB PIC 1(8) USAGE BIT VALUE B"11111111".
       01 I PIC 9(3).
       01 I-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE I = FUNCTION INTEGER-OF-BOOLEAN (B"101")
           MOVE I TO I-E
           DISPLAY "LITERAL  " I-E
           COMPUTE I = FUNCTION INTEGER-OF-BOOLEAN (BD)
           MOVE I TO I-E
           DISPLAY "DISPLAY  " I-E
           COMPUTE I = FUNCTION INTEGER-OF-BOOLEAN (BB)
           MOVE I TO I-E
           DISPLAY "BIT      " I-E
           COMPUTE I = FUNCTION INTEGER-OF-BOOLEAN
               (FUNCTION BOOLEAN-OF-INTEGER (200 8))
           MOVE I TO I-E
           DISPLAY "FUNCTION " I-E
           STOP RUN.
