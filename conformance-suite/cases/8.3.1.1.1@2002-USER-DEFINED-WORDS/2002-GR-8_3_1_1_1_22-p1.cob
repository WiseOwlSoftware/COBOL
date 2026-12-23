      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_22-p1
      *> rules: [2002-GR-8.3.1.1.1.22-p1, 2014-GR-8.3.1.1.1.22-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.22 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: A
      *> property-name identifies a means of getting information out of
      *> and passing information back into an object. The test DISPLAYs
      *> W, an unedited numeric item, which the suite forbids; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 5 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 W PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM PROPTEST.
