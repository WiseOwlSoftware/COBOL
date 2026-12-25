      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-15
      *> rules: [2002-GR-12.2.7.3-15, 2014-GR-8.3.1.1.1-L2.1,
      *>    2014-SR-8.3.1.1.1-3, 2014-GR-12.3.7.3-15,
      *>    2002-GR-8.3.1.1.1-L2.1, 2002-SR-8.3.1.1.1-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.3 GR15 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Lines 27 and 29 DISPLAY CNT OF OBJ, an unedited numeric PIC
      *> 9(3) item; the suite's portability rule forbids it. Its device
      *> form is implementor-defined (14.9.11.4 GR1); by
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
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 W-ED PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W-ED
           DISPLAY W-ED
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W-ED
           DISPLAY W-ED
           STOP RUN.
       END PROGRAM MAINPROG.
