      *>--- conformance-case
      *> id: figurative_constant_beside_a_group_of_no_positions
      *> rules: [GR-8.3.3.6.4-2, 2014-GR-8.3.1.2.5.3-2,
      *>    2002-GR-8.3.1.2.5.3-2, 1985-GR-IV.4.2.2.2.3-L2.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR2, §2014:8.3.1.2.5.3 GR2, §2002:8.3.1.2.5.3
      *> GR2 and §1985:IV.4.2.2.2.3 GRL2.1 (as amended in 1993): the
      *> string of a figurative constant associated with a data item is
      *> cut until its length is "equal either to 1 or to the number of
      *> character positions in the associated data item", "whichever
      *> is greater". The group A has no occurrence, so no character
      *> position, and each constant is one character. The comparison
      *> extends A with one space (§2023:8.8.4.2.7 GR2): a zero and a 1
      *> are not equal to it, a space is.
      *> Fails if the string is cut to the size of A: two operands
      *> without a character are equal, and each line says EQUAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGNOPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  A.
           02  B PIC X OCCURS 0 TO 3 TIMES DEPENDING ON K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = ZERO DISPLAY "ZERO EQUAL"
           ELSE DISPLAY "ZERO NOT EQUAL".
           IF A = ALL "1" DISPLAY "ALL 1 EQUAL"
           ELSE DISPLAY "ALL 1 NOT EQUAL".
           IF A = SPACE DISPLAY "SPACE EQUAL"
           ELSE DISPLAY "SPACE NOT EQUAL".
           STOP RUN.
