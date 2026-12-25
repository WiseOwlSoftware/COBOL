*>--- conformance-case
*> id: sr_14_9_44_3_1_corresponding_composite_per_pair
*> rules: [SR-14.9.44.3-1, 2002-SR-14.8.40.2-1, GR-14.9.44.4-5,
*>    2014-SR-14.9.40.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> 2023:14.9.44.3 SR1 c) (2014:14.9.40.2; 2002:14.8.40.2): in format 3 the composite is determined "by using the two corresponding
      *> operands for each separate pair". P has 25 digits and Q 20 decimal digits, 45 together: the statement is legal.
      *> P: 5 - 2 = 3; Q: .75 - .25 = .5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR14944A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P PIC 9(25) VALUE 2.
          05 Q PIC V9(20) VALUE .25.
       01 G2.
          05 P PIC 9(25) VALUE 5.
          05 Q PIC V9(20) VALUE .75.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING G1 FROM G2
           MOVE P OF G2 TO E
           DISPLAY E
           MOVE Q OF G2 TO E
           DISPLAY E
           STOP RUN.
