      *>--- conformance-case
      *> id: 2014-GR-8_3_1_1_1-L5_2
      *> rules: [2014-GR-8.3.1.1.1-L5.2, 2014-GR-14.9.5.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 GRL5.2 (COBOL words). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6CONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "s6convs"
               ON EXCEPTION DISPLAY "MISSED CALL"
           END-CALL
           CALL "S6ConvS"
               ON EXCEPTION DISPLAY "MISSED CALL 2"
           END-CALL
           CANCEL "s6CONVs"
           CALL "S6CONVS"
               ON EXCEPTION DISPLAY "MISSED CALL 3"
           END-CALL
           SET PP TO ADDRESS OF PROGRAM "s6convS"
           IF PP = NULL
               DISPLAY "MISSED ADDRESS"
           ELSE
               CALL PP
           END-IF
           STOP RUN.
       END PROGRAM S6CONV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6CONVS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 NX PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           ADD 1 TO N
           MOVE N TO NX
           DISPLAY "COUNT " NX
           GOBACK.
       END PROGRAM S6CONVS.
