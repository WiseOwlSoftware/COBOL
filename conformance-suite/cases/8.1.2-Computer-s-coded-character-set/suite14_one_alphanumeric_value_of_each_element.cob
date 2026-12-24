      *>--- conformance-case
      *> id: suite14_one_alphanumeric_value_of_each_element
      *> rules: [GR-8.1.2-p10, GR-8.1.2-p11, 2014-GR-8.1.1-p10,
      *>    2014-GR-8.1.1-p11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.1.1 p10: "The implementor shall specify one and only
      *> one alphanumeric coded character value associated with each
      *> of the following COBOL elements"; §2014:8.1.1 p11: "There
      *> shall be a single alphanumeric coded character value used for
      *> the figurative constant SPACE, for space filling of
      *> alphanumeric data items, and corresponding to the picture
      *> editing symbol 'B'."
      *> Which value it is, is the implementor's. That it is one is
      *> shown by comparing two places that hold the element. SPACE is
      *> compared with the fill of a longer item, the B insertion and
      *> a suppressed digit; ZERO with the 0 insertion and an edited
      *> digit; QUOTE with a quotation mark in a literal; each editing
      *> character with the character in a literal; and the currency
      *> sign of a fixed insertion with that of a floating one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ONEAV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SP PIC X VALUE SPACE.
       01 ZR PIC X VALUE ZERO.
       01 QT PIC X VALUE QUOTE.
       01 FIL PIC X(3).
       01 ED-B PIC XBX.
       01 ED-0 PIC X0X.
       01 ED-Z PIC ZZ9.
       01 ED-CR PIC 9CR.
       01 ED-DB PIC 9DB.
       01 ED-MINUS PIC -9.
       01 ED-PLUS PIC +9.
       01 ED-STAR PIC **9.
       01 ED-SLANT PIC 99/99.
       01 ED-COMMA PIC 9,999.
       01 ED-POINT PIC 9.9.
       01 ED-CS PIC $9.
       01 ED-CF PIC $$9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO FIL
           MOVE "AB" TO ED-B ED-0
           MOVE 0 TO ED-Z
           IF FIL (2:1) = SP AND FIL (3:1) = SP AND ED-B (2:1) = SP
               AND ED-Z (1:1) = SP AND SP = " "
               DISPLAY "SPACE ONE VALUE"
           ELSE DISPLAY "SPACE SEVERAL VALUES" END-IF
           IF ED-0 (2:1) = ZR AND ED-Z (3:1) = ZR AND ZR = "0"
               DISPLAY "ZERO ONE VALUE"
           ELSE DISPLAY "ZERO SEVERAL VALUES" END-IF
           IF QT = '"'
               DISPLAY "QUOTE ONE VALUE"
           ELSE DISPLAY "QUOTE SEVERAL VALUES" END-IF
           MOVE -5 TO ED-CR ED-DB ED-MINUS
           MOVE 5 TO ED-PLUS ED-STAR ED-CS ED-CF
           MOVE 1234 TO ED-SLANT ED-COMMA
           MOVE 1.5 TO ED-POINT
           IF ED-CR = "5CR" AND ED-DB = "5DB"
               DISPLAY "LETTERS ONE VALUE"
           ELSE DISPLAY "LETTERS SEVERAL VALUES" END-IF
           IF ED-MINUS = "-5" AND ED-PLUS = "+5" AND ED-STAR = "**5"
               DISPLAY "SIGNS ONE VALUE"
           ELSE DISPLAY "SIGNS SEVERAL VALUES" END-IF
           IF ED-SLANT = "12/34" AND ED-COMMA = "1,234"
               AND ED-POINT = "1.5"
               DISPLAY "SEPARATORS ONE VALUE"
           ELSE DISPLAY "SEPARATORS SEVERAL VALUES" END-IF
           IF ED-CS (1:1) = ED-CF (2:1)
               DISPLAY "CURRENCY ONE VALUE"
           ELSE DISPLAY "CURRENCY SEVERAL VALUES" END-IF
           STOP RUN.
