      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-2
      *> rules: [2002-GR-8.5.1.5.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 GR2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Without SYNCHRONIZED, display items align at a byte
      *> boundary (8.5.1.5.1 p1), so the explicit filler is the only
      *> filler: REC is 8 characters. Suite bars DISPLAY of unedited
      *> numerics; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FLD-A       PIC X(3).
           05  PAD-X       PIC X.
           05  FLD-B       PIC 9(4).
       01  B-OUT           PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO FLD-A
           MOVE "#" TO PAD-X
           MOVE 1234 TO FLD-B
           IF FUNCTION LENGTH (REC) = 8
               DISPLAY "LEN 8"
           ELSE
               DISPLAY "LEN NOT 8"
           END-IF
           DISPLAY FLD-A
           MOVE FLD-B TO B-OUT
           DISPLAY B-OUT
           STOP RUN.
