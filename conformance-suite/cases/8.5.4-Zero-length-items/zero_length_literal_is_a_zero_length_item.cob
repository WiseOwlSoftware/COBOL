      *>--- conformance-case
      *> id: zero_length_literal_is_a_zero_length_item
      *> rules: [GR-8.5.4-8, 2014-GR-8.5.4-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2023 8.5.4 item 8 (2014 8.5.4 item 8): "A zero-length
      *> literal" is a zero-length item, whose "length at runtime is
      *> zero". FUNCTION LENGTH of the alphanumeric, the hexadecimal
      *> and the national form, and of a concatenation of two of them
      *> (2023 8.8.3.3 GR2), is 0. DISPLAY transfers no data for it,
      *> and STRING none from it. A literal held as one space gives
      *> 1, "[ ]" and "A B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 R PIC X(4) VALUE "....".
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = FUNCTION LENGTH ("")
           DISPLAY "ALPHANUMERIC " N
           COMPUTE N = FUNCTION LENGTH (X"")
           DISPLAY "HEXADECIMAL  " N
           COMPUTE N = FUNCTION LENGTH (N"")
           DISPLAY "NATIONAL     " N
           COMPUTE N = FUNCTION LENGTH ("" & "")
           DISPLAY "CONCATENATED " N
           DISPLAY "[" "" "]"
           STRING "A" "" "B" DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
