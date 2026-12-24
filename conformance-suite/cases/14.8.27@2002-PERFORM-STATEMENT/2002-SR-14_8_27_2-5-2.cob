      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-5-2
      *> rules: [2002-SR-14.8.27.2-5, 2002-SR-14.8.27.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR5, an index-name in the VARYING or AFTER
      *> phrase: b) "The literal in the associated FROM phrase shall
      *> be a positive integer." c) "The literal in the associated BY
      *> phrase shall be a nonzero integer." SR6, an index-name in
      *> the FROM phrase: c) "The literal in the associated BY phrase
      *> shall be an integer." The elements hold their own letters,
      *> so each line shows the occurrence numbers the index took: 2,
      *> 5 and 8; 6, 4 and 2 with a negative BY; and an integer item
      *> from an index of 3 by 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEFGHI".
          05 TE PIC X OCCURS 9 INDEXED BY TX TY.
       01 N PIC 9.
       01 NE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING TX FROM 2 BY 3 UNTIL TX > 8
               DISPLAY "VARYING " TE (TX)
           END-PERFORM
           PERFORM VARYING TX FROM 6 BY -2 UNTIL TX < 2
               DISPLAY "DOWN " TE (TX)
               IF TX = 2
                   EXIT PERFORM
               END-IF
           END-PERFORM
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
               AFTER TY FROM 4 BY 5 UNTIL TY > 9
               MOVE N TO NE
               DISPLAY "AFTER " NE TE (TY)
           END-PERFORM
           SET TX TO 3
           PERFORM VARYING N FROM TX BY 2 UNTIL N > 7
               MOVE N TO NE
               DISPLAY "FROM INDEX " NE
           END-PERFORM
           STOP RUN.
