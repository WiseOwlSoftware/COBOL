      *>--- conformance-case
      *> id: pb7711_float_short_long_standard_decimal_underflow
      *> rules: [GR-14.7.5-4, GR-14.7.5-L3.5, 2014-GR-14.7.4-5,
      *>    2014-GR-14.7.4-L3.6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The ranges of FLOAT-SHORT and FLOAT-LONG are WiseOwl COBOL's
      *> (binary32 and binary64).
      *> The portable twin is
      *> pb7711_standard_decimal_underflow.
      *> An underflow into FLOAT-SHORT and FLOAT-LONG under
      *> ARITHMETIC IS STANDARD-DECIMAL. §2014:14.7.4 GR5: "if the
      *> associated resultant data item is of category numeric ..., and
      *> standard-binary or standard-decimal arithmetic is in effect",
      *> and no-phrase rule 6 sets EC-SIZE-TRUNCATION; §2023:14.7.5 GR4
      *> names every resultant, and its rule 5 sets the condition only
      *> while rounding is PROHIBITED.
      *> 1.0E-400 is within the standard-decimal intermediate data item
      *> (10**-6176 and up), so no operation on it is the underflow.
      *> The control stores 1.0E-20 in both.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7711SW.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S USAGE FLOAT-SHORT.
       01  L USAGE FLOAT-LONG.
       01  RAISED PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-P.
           MOVE FUNCTION EXCEPTION-STATUS TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1 TO S L
           COMPUTE S = 1.0E-60
               ON SIZE ERROR
                   IF S = 1 DISPLAY "S1 SIZE ERROR, S KEPT" END-IF
               NOT ON SIZE ERROR DISPLAY "S1 STORED"
           END-COMPUTE
           COMPUTE L = 1.0E-400
               ON SIZE ERROR
                   IF L = 1 DISPLAY "L1 SIZE ERROR, L KEPT" END-IF
               NOT ON SIZE ERROR DISPLAY "L1 STORED"
           END-COMPUTE
           MOVE "NONE" TO RAISED
           COMPUTE S = 1.0E-60.
           DISPLAY "S2 " RAISED
           MOVE "NONE" TO RAISED
           COMPUTE L = 1.0E-400.
           DISPLAY "L2 " RAISED
           COMPUTE S L = 1.0E-20
               ON SIZE ERROR DISPLAY "C SIZE ERROR"
               NOT ON SIZE ERROR
                   IF S > 0 AND L > 0 DISPLAY "C STORED" END-IF
           END-COMPUTE
           STOP RUN.
