      *>--- conformance-case
      *> id: unstring_all_delimiter_of_two_characters_85
      *> rules: [1985-GR-VI.6.27.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.4 GR8: "When the ALL phrase is specified, one
      *> occurrence or two or more contiguous occurrences of literal-1
      *> (figurative constant or not) or the content of the data item
      *> referenced by identifier-2 are treated as if they were only one
      *> occurrence, and one occurrence of literal-1 or the data item
      *> referenced by identifier-2 is moved to the receiving data item".
      *> The delimiter has two characters, in A literal-1 and in B the
      *> content of WS-DL. In ABxyxyCDxyE two contiguous occurrences
      *> follow AB, so the second receiving item is CD, and "xy" is
      *> moved to the DELIMITER IN item. One occurrence follows CD, and
      *> E ends the third receiving item.
      *> Fails if ALL goes on one character after each match, or if both
      *> occurrences or one character of the delimiter are moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSALL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-S    PIC X(11) VALUE "ABxyxyCDxyE".
       01  WS-R1   PIC X(4).
       01  WS-R2   PIC X(4).
       01  WS-R3   PIC X(4).
       01  WS-D1   PIC X(5).
       01  WS-D2   PIC X(5).
       01  WS-DL   PIC XX VALUE "xy".
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM CLEAR-PARA.
           UNSTRING WS-S DELIMITED BY ALL "xy"
               INTO WS-R1 DELIMITER IN WS-D1
                    WS-R2 DELIMITER IN WS-D2
                    WS-R3.
           DISPLAY "A [" WS-R1 "][" WS-D1 "][" WS-R2 "][" WS-D2 "]["
               WS-R3 "]".
           PERFORM CLEAR-PARA.
           UNSTRING WS-S DELIMITED BY ALL WS-DL
               INTO WS-R1 DELIMITER IN WS-D1
                    WS-R2 DELIMITER IN WS-D2
                    WS-R3.
           DISPLAY "B [" WS-R1 "][" WS-D1 "][" WS-R2 "][" WS-D2 "]["
               WS-R3 "]".
           STOP RUN.
       CLEAR-PARA.
           MOVE "****" TO WS-R1 WS-R2 WS-R3.
           MOVE "#####" TO WS-D1 WS-D2.
