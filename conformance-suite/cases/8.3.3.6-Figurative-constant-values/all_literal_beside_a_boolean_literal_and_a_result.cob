      *>--- conformance-case
      *> id: all_literal_beside_a_boolean_literal_and_a_result
      *> rules: [2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2,
      *>    GR-8.3.3.6.4-2, 2002-SR-8.3.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR2: "in association with a fixed-length data
      *> item, literal, or intermediate result, the string of characters
      *> is repeated character by character until the size of the
      *> resultant string is greater than or equal to the number of
      *> character positions" of it. §2014:8.3.1.2.5.3 GR2 and
      *> §2002:8.3.1.2.5.3 GR2 b) are the same rule.
      *> ALL B"10" beside the literal B"0110" is 1010, and 0110 AND 1010
      *> is 0010. (A B-OR B"0110") is the intermediate result 1110, and
      *> 1110 AND 1010 is 1010. If the constant kept its own two
      *> positions, B-AND would extend it on the right with zeros to 1000
      *> (§2023:8.8.2 rule 9, §2002:8.8.2 rule 7), and the results would
      *> be 0000 and 1000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1000".
       01  R PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = B"0110" B-AND ALL B"10"
           IF R = B"0010"
               DISPLAY "LITERAL OK"
           ELSE
               DISPLAY "LITERAL WRONG"
           END-IF
           COMPUTE R = (A B-OR B"0110") B-AND ALL B"10"
           IF R = B"1010"
               DISPLAY "RESULT OK"
           ELSE
               DISPLAY "RESULT WRONG"
           END-IF
           STOP RUN.
