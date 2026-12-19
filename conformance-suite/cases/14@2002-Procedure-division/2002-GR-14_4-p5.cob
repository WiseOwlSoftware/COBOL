      *>--- conformance-case
      *> id: 2002-GR-14_4-p5
      *> rules: [2002-GR-14.4-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p5 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: the program DISPLAYs the unedited numeric item N,
      *> whose display form the implementor decides; the rule's effect
      *> (IN PHRASE stays in the SIZE ERROR phrase) is right; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 E PIC Z.
       PROCEDURE DIVISION.
           ADD 1 TO N ON SIZE ERROR DISPLAY "SE1"
           END-ADD
           DISPLAY "AFTER1".
           ADD 1 TO N ON SIZE ERROR DISPLAY "SE2"
               DISPLAY "IN PHRASE".
           MOVE N TO E.
           DISPLAY "N=" E.
           STOP RUN.
