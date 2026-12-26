      *>--- conformance-case
      *> id: pb598_condition_name_value_size_national_bit
      *> rules: [SR-13.18.63.3-5, SR-13.18.63.3-10,
      *>    2014-SR-13.18.63.2-5, 2014-SR-13.18.63.2-6,
      *>    2002-SR-13.16.61.2-5, 2002-SR-13.16.61.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5 (§2014:13.18.63.2 SR5, §2002:13.16.61.2
      *> SR5): "National literals in the VALUE clause of an elementary
      *> item shall not exceed the size indicated by an explicit PICTURE
      *> clause." SR10 (SR6 in 2014 and 2002) says so of boolean
      *> literals, and §2023:13.18.63.3 SR24 applies it to
      *> condition-names. A condition-name is no elementary item and has
      *> no PICTURE clause of its own, so its literal may be longer than
      *> the conditional variable.
      *> Fails if a condition-name is held to the size of its
      *> conditional variable.
      *> In a comparison the shorter operand is extended on the right,
      *> with national spaces or with boolean zeros. SET to TRUE
      *> truncates the literal on the right. The contents are compared,
      *> since the display of these classes is not fixed.
      *> N1  NV N"AB", NC N"ABC": FALSE.
      *> N2  SET NC TO TRUE leaves N"AB", and NC is still FALSE.
      *> B1  BV B"10", BC B"101": B"100" is not B"101": FALSE.
      *> B2  SET BC TO TRUE leaves B"10", and BC is still FALSE.
      *> B3  A literal of the size of the item: TRUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB598P2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC N(2).
          88 NC VALUE N"ABC".
       01 BV PIC 1(2) USAGE BIT.
          88 BC VALUE B"101".
       01 DV PIC 1(2) USAGE BIT.
          88 DC VALUE B"10".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"AB" TO NV
           IF NC DISPLAY "N1=TRUE" ELSE DISPLAY "N1=FALSE" END-IF
           SET NC TO TRUE
           IF NV = N"AB"
               DISPLAY "N2=CUT"
           ELSE
               DISPLAY "N2=WRONG"
           END-IF
           IF NC DISPLAY "N2B=TRUE" ELSE DISPLAY "N2B=FALSE" END-IF
           MOVE B"10" TO BV
           IF BC DISPLAY "B1=TRUE" ELSE DISPLAY "B1=FALSE" END-IF
           SET BC TO TRUE
           IF BV = B"10"
               DISPLAY "B2=CUT"
           ELSE
               DISPLAY "B2=WRONG"
           END-IF
           IF BC DISPLAY "B2B=TRUE" ELSE DISPLAY "B2B=FALSE" END-IF
           MOVE B"10" TO DV
           IF DC DISPLAY "B3=TRUE" ELSE DISPLAY "B3=FALSE" END-IF
           STOP RUN.
