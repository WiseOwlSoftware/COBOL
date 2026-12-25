      *>--- conformance-case
      *> id: constant_lengths_of_qualified_names
      *> rules: [2002-SR-13.9.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.9.2 SR3: "Data-name-1 and data-name-2 may be
      *> qualified." F is in G1 with three characters and in G2 with
      *> seven, so only the qualifier says which one is meant. K1 is
      *> the length of F OF G2, 7, and K2 the length in bytes of F OF
      *> G1. Fails if the first F, or the last, is taken for both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28CLQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 F PIC X(3).
       01 G2.
          05 F PIC X(7).
       01 K1 CONSTANT AS LENGTH OF F OF G2.
       01 K2 CONSTANT AS BYTE-LENGTH OF F OF G1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF K1 = 7
               DISPLAY "LENGTH OF THE SECOND"
           ELSE
               DISPLAY "LENGTH WRONG"
           END-IF
           IF K2 = FUNCTION BYTE-LENGTH (F OF G1)
               DISPLAY "BYTE-LENGTH OF THE FIRST"
           ELSE
               DISPLAY "BYTE-LENGTH WRONG"
           END-IF
           STOP RUN.
