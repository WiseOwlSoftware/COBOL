      *>--- conformance-case
      *> id: 2014-FMT-13_4_1-2
      *> rules: [2014-FMT-13.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.1 (File section). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFSDT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "rfs1".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 K-LEN CONSTANT AS 4.
       01 T-REC TYPEDEF.
           05 T-K PIC X.
           05 T-D PIC X(3).
       01 SR1 TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S1 ASCENDING KEY T-K OF SR1
               INPUT PROCEDURE IN-1 OUTPUT PROCEDURE OUT-1
           STOP RUN.
       IN-1.
           MOVE "zzzz" TO SR1
           RELEASE SR1
           MOVE "abcd" TO SR1
           RELEASE SR1.
       OUT-1.
           RETURN S1 AT END DISPLAY "END" END-RETURN
           DISPLAY SR1(1:K-LEN).
