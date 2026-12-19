      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-3
      *> rules: [2002-GR-13.16.17.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> if a default value has been assigned to the item and DEFAULT
      *> NONE is not specified, the item's default value is moved to
      *> identifier-1. 123 is right, but OUT-AMT is unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-FLAG PIC X.
          05 IN-AMT  PIC 9(3)
                     PRESENT WHEN IN-FLAG = "Y"
                     DEFAULT IS 123
                     DESTINATION IS OUT-AMT.
       01 OUT-AMT PIC 9(3) VALUE 0.
       01 OUT-ED  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO IN-FLAG
           MOVE 456 TO IN-AMT
           VALIDATE IN-REC
           MOVE OUT-AMT TO OUT-ED
           DISPLAY OUT-ED
           STOP RUN.
