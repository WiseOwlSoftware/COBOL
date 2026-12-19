      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-10
      *> rules: [2002-SR-14.8.36.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR10 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR10
      *> permits SAME SORT AREA for sort files used in different SORT
      *> statements; but DISPLAY SB-REC shows an unedited numeric, and
      *> SA-REC's order reads the native sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPH.
       SPECIAL-NAMES.
           ALPHABET STD-ALPH IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-A ASSIGN TO "SORTA".
           SELECT SORT-B ASSIGN TO "SORTB".
       I-O-CONTROL.
           SAME SORT AREA FOR SORT-A SORT-B.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-A.
       01  SA-REC PIC X(3).
       SD  SORT-B.
       01  SB-REC PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-ED  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-A ON ASCENDING KEY SA-REC
               INPUT PROCEDURE IS IN-A
               OUTPUT PROCEDURE IS OUT-A
           SORT SORT-B ON DESCENDING KEY SB-REC
               INPUT PROCEDURE IS IN-B
               OUTPUT PROCEDURE IS OUT-B
           STOP RUN.
       IN-A.
           MOVE "BBB" TO SA-REC
           RELEASE SA-REC
           MOVE "AAA" TO SA-REC
           RELEASE SA-REC
           MOVE "CCC" TO SA-REC
           RELEASE SA-REC.
       OUT-A.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-A
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "A " SA-REC
               END-RETURN
           END-PERFORM.
       IN-B.
           MOVE 1 TO SB-REC
           RELEASE SB-REC
           MOVE 3 TO SB-REC
           RELEASE SB-REC
           MOVE 2 TO SB-REC
           RELEASE SB-REC.
       OUT-B.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-B
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE SB-REC TO WS-ED
                       DISPLAY "B " WS-ED
               END-RETURN
           END-PERFORM.
