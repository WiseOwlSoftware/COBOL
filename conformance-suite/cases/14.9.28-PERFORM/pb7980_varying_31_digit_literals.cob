      *>--- conformance-case
      *> id: pb7980_varying_31_digit_literals
      *> rules: [SR-14.9.28.3-6, 2014-SR-14.9.27.2-7,
      *>     2002-SR-14.8.27.2-7, SR-14.9.28.3-4,
      *>     2014-SR-14.9.27.2-5, 2002-SR-14.8.27.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. BY and FROM literals of 31 digits. "The
      *> literal in the BY phrase shall not be zero" (§2002:14.8.27.2
      *> SR7, §2014:14.9.27.2 SR7, §2023:14.9.28.3 SR6). A BY literal
      *> of 31 decimals whose last digit is 1 is not zero. Four
      *> executions of the body add it four times: X goes from 0 to 4
      *> units and Y from ...901 to ...905 of the 31st decimal. "The
      *> literal in the associated FROM phrase shall be a positive
      *> integer" (§2002:14.8.27.2 SR5 b), §2014:14.9.27.2 SR5 b),
      *> §2023:14.9.28.3 SR4 b)): the FROM literal of the index is
      *> one. That statement is not executed, since the table has no
      *> such occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC V9(31).
       01 Y PIC V9(31).
       01 N PIC 9 VALUE 0.
       01 T.
          02 E PIC 9 OCCURS 9 INDEXED BY I.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING X FROM 0
              BY .0000000000000000000000000000001 UNTIL N > 3
              ADD 1 TO N
           END-PERFORM
           IF X = .0000000000000000000000000000004
              DISPLAY "X EXACT" ELSE DISPLAY "X WRONG" END-IF
           MOVE 0 TO N
           PERFORM VARYING Y
              FROM .1234567890123456789012345678901
              BY .0000000000000000000000000000001 UNTIL N > 3
              ADD 1 TO N
           END-PERFORM
           IF Y = .1234567890123456789012345678905
              DISPLAY "Y EXACT" ELSE DISPLAY "Y WRONG" END-IF
           IF N = 0
              PERFORM VARYING I
                 FROM 1234567890123456789012345678901
                 BY 1 UNTIL N > 3
                 ADD 1 TO N
              END-PERFORM
           END-IF
           DISPLAY "N " N
           STOP RUN.
