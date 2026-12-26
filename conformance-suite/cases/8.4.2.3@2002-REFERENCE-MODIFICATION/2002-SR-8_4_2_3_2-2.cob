      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-2
      *> rules: [2002-SR-8.4.2.3.2-2, 2002-GR-8.4.2.1.3-1,
      *>    2014-GR-8.4.2.1.3-1, GR-8.4.3.1.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.2 SR2: a function-identifier that is reference
      *> modified references an alphanumeric or national function.
      *> §2023:8.4.3.1.4 GR1 (§2014:8.4.2.1.3 GR1, §2002:8.4.2.1.3 GR1):
      *> "a function-identifier with arguments applies the function-name
      *> on the left to a list of arguments", and after it "a reference
      *> modifier applies to the identifier on the left". The value of
      *> REVERSE is jihgfedcba, so (1:4) of it is jihg and (7:) is dcba.
      *> Fails if the modifier is applied to the argument first: (1:4)
      *> prints dcba then and (7:) prints jihg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "abcdefghij".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE(WS-TEXT)(2:3)
           DISPLAY FUNCTION REVERSE(WS-TEXT)(1:4)
           DISPLAY FUNCTION REVERSE(WS-TEXT)(7:)
      *> A national function: its argument is national.
           IF FUNCTION UPPER-CASE(N"abcd")(2:2) = N"BC"
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "NOT BC"
           END-IF
           STOP RUN.
