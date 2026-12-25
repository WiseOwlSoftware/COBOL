      *>--- conformance-case
      *> id: boolean_expression_compared_with_all_literal
      *> rules: [2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2,
      *>    GR-8.3.3.6.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.2 (§2002:8.8.4.1.1, §2014:8.8.4.1.1): a boolean
      *> relation compares two boolean expressions, and §2023:8.8.2
      *> (§2002:8.8.2, §2014:8.8.2) lists among them "the figurative
      *> constant ALL literal, where literal is a boolean literal".
      *> §2023:8.3.3.6.4 GR2 (§2002:8.3.1.2.5.3 GR2, §2014:8.3.1.2.5.3
      *> GR2): in association with an intermediate result the constant is
      *> repeated until it has the size of the result.
      *> A B-OR B is 111111. ALL B"1" beside it is 111111: equal. ALL
      *> B"10" is 101010: not equal. B-NOT A is 001111, and ALL B"001" is
      *> 001001: not equal. If the constant kept its own length, zeros
      *> would extend it (§2023:8.8.4.2.8 rule 2) and the first
      *> comparison would be false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(6) VALUE B"110000".
       01 B PIC 1(6) VALUE B"001111".
       PROCEDURE DIVISION.
       MAIN-P.
           IF (A B-OR B) = ALL B"1"
               DISPLAY "1 EQUAL"
           ELSE
               DISPLAY "1 NOT EQUAL"
           END-IF
           IF ALL B"10" = (A B-OR B)
               DISPLAY "2 EQUAL"
           ELSE
               DISPLAY "2 NOT EQUAL"
           END-IF
           IF B-NOT A = ALL B"001"
               DISPLAY "3 EQUAL"
           ELSE
               DISPLAY "3 NOT EQUAL"
           END-IF
           STOP RUN.
