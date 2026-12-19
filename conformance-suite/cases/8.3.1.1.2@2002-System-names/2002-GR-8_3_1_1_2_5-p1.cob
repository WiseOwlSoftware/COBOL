      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_5-p1
      *> rules: [2002-GR-8.3.1.1.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.5 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: An entry-convention-name identifies attributes of
      *> the linkage mechanism by which a function, method, or program
      *> is to receive control; what the text leaves to the implementor,
      *> which this test does not show: The entry-convention-names are
      *> system-names the implementor defines; the 2002 text names none,
      *> so no portable program can name one. The test also DISPLAYs
      *> unedited numeric items, whose device form 14.9.11.4 GR 1 leaves
      *> to the implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 5.
       01 WS-OUT PIC X(3).
       PROCEDURE DIVISION.
           MOVE WS-VAL TO WS-OUT
           DISPLAY "BEFORE " WS-OUT
           CALL "ECSUB" USING BY REFERENCE WS-VAL
           MOVE WS-VAL TO WS-OUT
           DISPLAY "AFTER " WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SB-OUT PIC X(3).
       LINKAGE SECTION.
       01 LK-VAL PIC 9(3).
       PROCEDURE DIVISION USING LK-VAL.
           MOVE LK-VAL TO SB-OUT
           DISPLAY "SUB GOT CONTROL " SB-OUT
           ADD 10 TO LK-VAL
           EXIT PROGRAM.
       END PROGRAM ECSUB.
       END PROGRAM ECMAIN.
