      *>--- conformance-case
      *> id: suite14_hexadecimal_national_literal_of_no_character
      *> rules: [GR-8.3.3.5.4-4, 2014-GR-8.3.1.2.4.3-4, GR-8.3.3.5.4-1,
      *>    2014-GR-8.3.1.2.4.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.4.3 GR4: "If hex-character-sequence-1 is not
      *> specified the literal is a zero-length literal"
      *> Its length is 0, and moved to a national item it is SPACE
      *> (§2014:14.9.24.3 GR2). How many hexadecimal digits make a
      *> character is the implementor's (§2014:8.3.1.2.4.2 SR5), so no
      *> portable program writes one that has a character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NXNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9 VALUE 9.
       01 N3 PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (NX"") TO L
           IF L = 0 DISPLAY "QUOTATION MARKS, LENGTH 0"
           ELSE DISPLAY "QUOTATION MARKS, LENGTH NOT 0" END-IF
           MOVE 9 TO L
           MOVE FUNCTION LENGTH (NX'') TO L
           IF L = 0 DISPLAY "APOSTROPHES, LENGTH 0"
           ELSE DISPLAY "APOSTROPHES, LENGTH NOT 0" END-IF
           MOVE NX"" TO N3
           IF N3 = SPACE DISPLAY "MOVED AS SPACE"
           ELSE DISPLAY "NOT MOVED AS SPACE" END-IF
           STOP RUN.
