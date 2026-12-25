      *>--- conformance-case
      *> id: pb5776_string_odo_group_receiver_maximum_length_2023
      *> rules: [GR-13.18.38.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB5776 - §1985:VI.5.8.4 GR3b: when a group holding an OCCURS DEPENDING ON table whose object (data-name-1)
      *> is inside the group is a receiving item, "the maximum length of the group will be used" (§2023:13.18.38.4 GR8b
      *> the same). §1985:VI.6.25.4 GR1 makes identifier-3 the receiving item, GR4a moves characters with no space filling
      *> and GR8 changes only the positions referenced.  HN is 1 before each statement, and the string holds the new
      *> count as its first character, so every element read was stored by the statement and is within the count.
      *> A  STRING "3abc" at pointer 1 stores into positions 1 to 4 of the 6: no overflow, H is "3abc", the pointer is
      *>    5.  A group taken at its current extent (2 positions) overflows after "3a".
      *> B  STRING "5abcdef" sends 7 characters into the 6 positions: that overflows by GR8a, stores the first 6
      *>    ("5abcde") and leaves the pointer at 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5776A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 HN PIC 9.
          05 HE PIC X OCCURS 1 TO 5 TIMES DEPENDING ON HN.
       01 PTR PIC 99.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO HN.
           MOVE "5*****" TO H.
           MOVE 1 TO HN.
           MOVE 1 TO PTR.
           STRING "3abc" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-STRING.
           MOVE PTR TO PTR-E
           DISPLAY "A H=[" H "] PTR=" PTR-E.
           MOVE 1 TO HN.
           MOVE 1 TO PTR.
           STRING "5abcdef" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-STRING.
           MOVE PTR TO PTR-E
           DISPLAY "B H=[" H "] PTR=" PTR-E.
           STOP RUN.
