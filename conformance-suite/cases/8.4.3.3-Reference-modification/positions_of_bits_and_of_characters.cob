      *>--- conformance-case
      *> id: positions_of_bits_and_of_characters
      *> rules: [2002-GR-8.4.2.3.3-5, 2014-GR-8.4.2.3.3-5,
      *>    GR-8.4.3.3.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.3 GR5a: "If the usage of identifier-1 is bit,
      *> positions used in evaluation are bit positions; otherwise,
      *> positions used in evaluation are character positions."
      *> B is 10110001: three bits from the third are 110, and from the
      *> sixth to the end 001. N is ABCDE: two characters from the
      *> second are BC, and from the fourth to the end DE. A compiler
      *> that counts bytes has other bits and half characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITCHAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"10110001".
       01 N PIC N(5) VALUE N"ABCDE".
       01 I PIC 9 VALUE 6.
       PROCEDURE DIVISION.
       MAIN-P.
           IF B (3:3) = B"110" DISPLAY "BITS" ELSE DISPLAY "NOT" END-IF
           IF B (I:) = B"001" DISPLAY "LAST BITS"
               ELSE DISPLAY "NOT" END-IF
           IF N (2:2) = N"BC" DISPLAY "CHARACTERS"
               ELSE DISPLAY "NOT" END-IF
           IF N (I - 2:) = N"DE" DISPLAY "LAST CHARACTERS"
           ELSE DISPLAY "NOT" END-IF
           STOP RUN.
