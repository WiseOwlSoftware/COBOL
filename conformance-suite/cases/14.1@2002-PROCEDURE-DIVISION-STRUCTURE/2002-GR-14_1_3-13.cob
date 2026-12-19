      *>--- conformance-case
      *> id: 2002-GR-14_1_3-13
      *> rules: [2002-GR-14.1.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR13 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR13: when either element is other than a
      *> COBOL runtime element, the implementor shall specify the
      *> restrictions and mechanisms for all supported language
      *> products; what the text leaves to the implementor, which this
      *> test does not show: 'the implementor shall specify the
      *> restrictions and mechanisms for all supported language
      *> products' leaves open which non-COBOL products exist and how
      *> they match parameters, represent data and return values. The
      *> test's COBOL-to-COBOL call never reaches GR13; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 5.
       01 WS-B PIC 9(3) VALUE 7.
       01 WS-OUT PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPRG" USING BY REFERENCE WS-A BY CONTENT WS-B
           MOVE WS-A TO WS-OUT
           DISPLAY WS-OUT
           MOVE WS-B TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(3).
       01 LB PIC 9(3).
       PROCEDURE DIVISION USING LA LB.
           ADD LB TO LA
           MOVE 0 TO LB
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
