      *>--- conformance-case
      *> id: 2014-SR-13_18_18_2-1
      *> rules: [SR-13.18.18.3-1, 2014-SR-13.18.18.2-1,
      *>    2002-SR-13.16.17.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR1 (§2014:13.18.18.2 SR1, §2002:13.16.17.2
      *> SR1): a syntactically correct MOVE statement shall result
      *> "when that data item is the receiving operand and the subject
      *> of the entry, qualified and subscripted where necessary, is
      *> the sending operand."
      *> Q has two items F, one in Q1 and one in Q2, so each subject
      *> needs its qualifier. F of Q1 holds 7 and goes to OUT-1, F of
      *> Q2 holds 8 and goes to OUT-2. A compiler that forms the MOVE
      *> with the name F alone refuses the entries as ambiguous, or
      *> moves the same F twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q.
          05 Q1.
             10 F PIC 9 DESTINATION OUT-1.
          05 Q2.
             10 F PIC 9 DESTINATION OUT-2.
       01 OUT-1  PIC X VALUE "0".
       01 OUT-2  PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "78" TO Q
           VALIDATE Q
           DISPLAY "[" OUT-1 "][" OUT-2 "]"
           STOP RUN.
