      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_2_1-p1
      *> rules: [1985-GR-X.2.1-p1]
      *> accept: [85]
      *>---
      *> §1985:X.2.1 p1 (NESTED SOURCE PROGRAMS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X VALUE "A" GLOBAL.
          88 W-A-ON VALUE "A".
       PROCEDURE DIVISION.
       P-1.
           CALL "XIN".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       DATA DIVISION.
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "W-A=" W-A.
           IF W-A-ON DISPLAY "ON".
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.
      *>--- test
      *> id: 1985-GR-X_2_2-p2
      *> rules: [1985-GR-X.2.2-p2]
      *> accept: [85]
      *>---
      *> §1985:X.2.2 p2 (NESTED SOURCE PROGRAMS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22A.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "A".
           CALL "X22B".
           EXIT PROGRAM.
       END PROGRAM X22A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22B.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM X22B.
      *>--- test
      *> id: 1985-SR-X_2_2-p1
      *> rules: [1985-SR-X.2.2-p1]
      *> portable: unverified
      *>---
      *> §1985:X.2.2 p1 (NESTED SOURCE PROGRAMS). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC XX VALUE "OK".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "W=" W.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_2_3-p1
      *> rules: [1985-SR-X.2.3-p1]
      *> accept: [85]
      *>---
      *> §1985:X.2.3 p1 (NESTED SOURCE PROGRAMS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-99 g2: X.2.3 p1 at --std 85. A source program presented in
      * the general format's order: identification, environment,
      * data and procedure divisions, a contained source-program and
      * end-program-headers. Expected: INNER RAN then STRUCT OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "N" IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNER".
           IF WS-FLAG = "Y"
               DISPLAY "STRUCT OK"
           ELSE
               DISPLAY "STRUCT FAIL"
           END-IF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       IN-PARA.
           DISPLAY "INNER RAN".
           MOVE "Y" TO WS-FLAG.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
