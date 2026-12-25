*>--- conformance-case
*> id: subtract-corresponding-pair-over-31-digits
*> rules: [2002-SR-14.8.40.2-1, 2014-SR-14.9.40.2-1,
*>    SR-14.9.44.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: sr_14_9_44_3_1_corresponding_composite_per_pair
*> source-format: free
*>---
*> §2023:14.9.44.3 SR1 c) (§2014:14.9.40.2, §2002:14.8.40.2): in
*> format 3 the composite of operands "is determined by using the
*> two corresponding operands for each separate pair of
*> corresponding data items." The pair Q has 20 digits before the
*> decimal point and 12 after it, 32 in all, which is more than
*> the 31 that the rules of the arithmetic statements allow. The
*> control has 20 digits in both. Fails if the marked line is
*> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P PIC 9(25) VALUE 2.
          05 Q PIC 9(20) VALUE 1.
       01 G2.
          05 P PIC 9(25) VALUE 5.
          05 Q PIC V9(12) VALUE .75.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING G1 FROM G2 *> <<
           MOVE P OF G2 TO E
           DISPLAY E
           MOVE Q OF G2 TO E
           DISPLAY E
           STOP RUN.
