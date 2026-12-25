      *>--- conformance-case
      *> id: 2014-SR-8_4_2_3_2-2
      *> rules: [2014-SR-8.4.2.3.2-2, 2002-SR-8.4.2.3.2-2,
      *>    SR-8.4.3.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.3.2 SR2, the same in §2002:8.4.2.3.2 SR2 and
      *> §2023:8.4.3.3.3 SR2: "If identifier-1 is a function-identifier,
      *> it shall reference an alphanumeric, boolean, or national
      *> function." The value of the boolean function is 00001010, and
      *> its positions 5 to 8 are 1010.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (10, 8) (5:4) TO B
           IF B = B"1010"
               DISPLAY "1010"
           ELSE
               DISPLAY "NOT 1010"
           END-IF
           STOP RUN.
