      *>--- conformance-case
      *> id: move_to_national_group_and_bit_group
      *> rules: [GR-14.9.25.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR4: "Bit group items and national group
      *> items are treated as elementary items in the MOVE
      *> statement."
      *> NG is a national item for the MOVE, so "AB" is converted to
      *> national characters and the third character is a national
      *> space. BG is a boolean item, so B"11" is aligned at its left
      *> and filled with zeros. A group move would store the
      *> characters of the sending operand as they are, and
      *> alphanumeric spaces after them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVNGBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          02 NE PIC N(3) VALUE N"???".
       01 BG GROUP-USAGE BIT.
          02 BE PIC 1(4) USAGE BIT VALUE B"0110".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO NG
           IF NE (1:1) = N"A" AND NE (2:1) = N"B" AND NE (3:1) = N" "
               DISPLAY "NATIONAL GROUP: ELEMENTARY MOVE"
           ELSE
               DISPLAY "NATIONAL GROUP IS WRONG"
           END-IF
           MOVE B"11" TO BG
           IF BE = B"1100"
               DISPLAY "BIT GROUP: ELEMENTARY MOVE"
           ELSE
               DISPLAY "BIT GROUP IS WRONG"
           END-IF
           STOP RUN.
