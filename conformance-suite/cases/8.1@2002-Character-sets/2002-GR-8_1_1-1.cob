      *>--- conformance-case
      *> id: 2002-GR-8_1_1-1
      *> rules: [2002-GR-8.1.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.1.1 GR1: "The number of bytes used in the memory of
      *> the computer to represent characters in the alphanumeric coded
      *> character set shall be the same for all characters in that
      *> coded character set; the number of bytes shall be determined
      *> at compile time." How many bytes that is is the implementor's.
      *> The letter A and the asterisk have the same number, and the
      *> three characters A, asterisk and Z have three times as many.
      *> A compiler whose BYTE-LENGTH function gives two of these
      *> characters different numbers displays DIFFERENT BYTES or NOT
      *> PROPORTIONAL. A difference in other characters is not seen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSZ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1      PIC 9(4).
       01  N2      PIC 9(4).
       01  N3      PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N1 = FUNCTION BYTE-LENGTH("A")
           COMPUTE N2 = FUNCTION BYTE-LENGTH("*")
           COMPUTE N3 = FUNCTION BYTE-LENGTH("A*Z")
           IF N1 = N2
               DISPLAY "SAME BYTES FOR A AND *"
           ELSE
               DISPLAY "DIFFERENT BYTES"
           END-IF
           IF N3 = 3 * N1
               DISPLAY "THREE CHARS THREE TIMES ONE"
           ELSE
               DISPLAY "NOT PROPORTIONAL"
           END-IF
           STOP RUN.
