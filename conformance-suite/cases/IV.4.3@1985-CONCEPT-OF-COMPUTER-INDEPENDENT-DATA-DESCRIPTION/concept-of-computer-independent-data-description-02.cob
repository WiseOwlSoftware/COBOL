      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_3_8-p4
      *> rules: [1985-GR-IV.4.3.8-p4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8 p4 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.8-p4: subscripting and reference modification
      * are evaluated once as the first operation of the statement
      * (STRING has no rule of its own). PTR redefines B, which the
      * STRING changes while it runs.
      * 1) C (PTR) stays C (1): C1=0004, C123=0000.
      * 2) delimiter D (PTR:1) stays D (1:1) = "X": B becomes 121; a
      *    re-evaluated D (101:1) = "2" would stop it at 101.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05ONCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC X(10) VALUE "123 ".
       01  A2          PIC X(10) VALUE "12X3".
       01  B           PIC XXX.
       01  PTR REDEFINES B PIC 999.
       01  D           PIC X(200).
       01  CC.
           02  C       PIC 9(4) OCCURS 200 TIMES.
       01  C-E1 PIC ZZZ9.
       01  C-E2 PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE ZERO TO CC.
           MOVE 1 TO PTR.
           MOVE 1 TO C (1).
           STRING A DELIMITED BY SPACE INTO B WITH POINTER C (PTR)
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-STRING.
           DISPLAY "B=" B.
           MOVE C (1) TO C-E1
           DISPLAY "C1=" C-E1.
           MOVE C (123) TO C-E2
           DISPLAY "C123=" C-E2.
           MOVE ALL "2" TO D.
           MOVE "X" TO D (1:1).
           MOVE 1 TO PTR.
           STRING A2 DELIMITED BY D (PTR:1) INTO B.
           DISPLAY "B2=" B.
           EXIT PROGRAM.
       END PROGRAM S05ONCE.
      *>--- test
      *> id: pb5924-uniq-ref-ambiguous-85
      *> rules: [1985-SR-IV.4.3.8-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8 (cite.py: OK): "must contain a reference which uniquely identifies that resource"
      *> X names an item of G1 and of G2; MOVE 1 TO X identifies no one resource: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQAMB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X  PIC 9.
       01  G2.
           05  X  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO X.
           STOP RUN.
      *>--- test
      *> id: pb5924-uniq-ref-qualified-85
      *> rules: [1985-SR-IV.4.3.8-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8 (cite.py: OK): "must contain a reference which uniquely identifies that resource"
      *> Each reference to the two X items is made unique by qualification; each identifies its own item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X  PIC 9.
       01  G2.
           05  X  PIC 9.
       01  X-E1 PIC X.
       01  X-E2 PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO X OF G1.
           MOVE 2 TO X IN G2.
           MOVE X OF G1 TO X-E1
           MOVE X IN G2 TO X-E2
           DISPLAY "G1=" X-E1 " G2=" X-E2.
           EXIT PROGRAM.
       END PROGRAM UNIQQUAL.
