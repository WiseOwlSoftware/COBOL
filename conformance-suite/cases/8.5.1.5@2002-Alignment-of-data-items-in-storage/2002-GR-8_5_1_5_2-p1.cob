      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_2-p1
      *> rules: [2002-GR-8.5.1.5.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.2 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does 'aligned at a natural national
      *> character boundary' require implicit slack after an odd-length
      *> alphanumeric item in a group (seen via FUNCTION BYTE-LENGTH of
      *> the group), or is the boundary implementor-defined? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A1 PIC X.
          05 N1 PIC N(3) USAGE NATIONAL.
          05 A2 PIC X.
          05 N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Q" TO A1
           MOVE N"ABC" TO N1
           MOVE "Z" TO A2
           MOVE N"DE" TO N2
           IF N1 = N"ABC"
              DISPLAY "N1 OK"
           ELSE
              DISPLAY "N1 BAD"
           END-IF
           IF N2 = N"DE"
              DISPLAY "N2 OK"
           ELSE
              DISPLAY "N2 BAD"
           END-IF
           IF FUNCTION LENGTH(N1) = 3
              DISPLAY "LEN OK"
           ELSE
              DISPLAY "LEN BAD"
           END-IF
           DISPLAY A1 A2
           STOP RUN.
