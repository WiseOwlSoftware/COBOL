      *>--- conformance-case
      *> id: SR-8_7_5_2-11
      *> rules: [SR-8.7.5.2-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR11 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 4.
       01 S1 PIC X(4) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A <> B
               DISPLAY "A-B NOT EQUAL"
           ELSE
               DISPLAY "A-B EQUAL"
           END-IF
           IF A <> C
               DISPLAY "A-C NOT EQUAL"
           ELSE
               DISPLAY "A-C EQUAL"
           END-IF
           IF S1 <> "ABC"
               DISPLAY "S1 NOT EQUAL"
           ELSE
               DISPLAY "S1 EQUAL"
           END-IF
           IF NOT A <> B
               DISPLAY "NOT A-B NE TRUE"
           ELSE
               DISPLAY "NOT A-B NE FALSE"
           END-IF
           STOP RUN.
