      *>--- conformance-case
      *> id: 2002-RV-15_27-p1
      *> rules: [2002-RV-15.27-p1, 2014-RV-15.6-T22.23,
      *>    2014-RV-15.29-p1, 2014-RV-15.29-p2, 2002-RV-15.27-p2,
      *>    2002-RV-15.5-T22.22]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.27 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WITH LOCATION (kb/Work PB7259): without it, whether the
      *> statement name is saved is the implementor's choice
      *> (§2002:7.2.19.3 GR5; §2002:15.27.2 RV1 gives 31 spaces when
      *> it is not), and WiseOwl saves none (B.1 item 168).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A     PIC 9(2) VALUE 99.
       01  WS-B     PIC 9(2) VALUE 0.
       01  WS-NAME  PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-B = WS-A + 1
               ON SIZE ERROR
                   MOVE FUNCTION EXCEPTION-STATEMENT TO WS-NAME
                   DISPLAY WS-NAME
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
