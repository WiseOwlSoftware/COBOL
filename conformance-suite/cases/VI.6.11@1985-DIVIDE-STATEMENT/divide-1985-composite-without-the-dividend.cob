      *>--- conformance-case
      *> id: divide-1985-composite-without-the-dividend
      *> rules: [1985-SR-VI.6.11.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.3 SR3: the composite of operands is "the
      *> hypothetical data item resulting from the superimposition
      *> of all receiving data items (except the REMAINDER data
      *> item) of a given statement". With the GIVING phrase only Q
      *> receives, and it has 18 digits. The dividend A has a
      *> decimal place: counted too, it would make 19. 7.5 / 2.5 = 3
      *> in both forms of the statement. Fails if the operand after
      *> INTO, a receiving item where there is no GIVING, or the one
      *> before BY is counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133DIVD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 7.5.
       01  Q PIC 9(18) VALUE 0.
       01  Q-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 2.5 INTO A GIVING Q.
           MOVE Q TO Q-E.
           DISPLAY "INTO " Q-E.
           MOVE 0 TO Q.
           DIVIDE A BY 2.5 GIVING Q.
           MOVE Q TO Q-E.
           DISPLAY "BY " Q-E.
           STOP RUN.
