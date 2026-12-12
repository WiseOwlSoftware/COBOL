      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6021-occurs-signed-integer-85
      *> rules: [1985-SR-III.2-p142]
      *> portable: unverified
      *>---
      *> kb/Work PB6021. §1985:III.2 p142: "Where the term 'integer'
      *> appears in the general formats, integer must be a numeric
      *> literal which is an integer, and it must be neither signed nor
      *> zero unless explicitly allowed by the rules for that format."
      *> No rule of the OCCURS format allows a sign, so OCCURS +3 is
      *> refused, once, by that rule: COBOL7737 (the sign half of the
      *> integer screen whose zero half is COBOL2386,
      *> 1985-SR-III_2-p142). It used to be the parse error COBOL0001
      *> with COBOL1941 naming the entry's closed clause list.
      *> Control: the same entry with OCCURS 3 compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6021S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS +3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P6021S ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-III_2-p212
      *> rules: [1985-SR-III.2-p212]
      *> accept: [85]
      *>---
      *> §1985:III.2 p212 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P212PARA.
       AUTHOR.
       INSTALLATION.
       DATE-WRITTEN.
       DATE-COMPILED.
       SECURITY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
       SPECIAL-NAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-START.
           GO TO P-EMPTY.
       P-EMPTY.
       P-ONE.
           ADD 1 TO N.
       P-TWO.
           ADD 1 TO N. ADD 1 TO N.
       P-END.
           IF N = 3
               DISPLAY "P212 OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "P212 FAIL " N-E.
           EXIT PROGRAM.
       END PROGRAM P212PARA.
      *>--- test
      *> id: 1985-SR-III_2-p213
      *> rules: [1985-SR-III.2-p213]
      *> accept: [85]
      *>---
      *> §1985:III.2 p213 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P213HDR.
       AUTHOR. A COMMENT ENTRY.
       INSTALLATION. A COMMENT ENTRY.
       DATE-WRITTEN. 21 NOV 2026.
       DATE-COMPILED. ANYTHING.
       SECURITY. NONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER.
       OBJECT-COMPUTER. ANY-COMPUTER.
       SPECIAL-NAMES. DECIMAL-POINT IS COMMA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P213.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1,5.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT F.
           MOVE "ABCD" TO R.
           WRITE R.
           CLOSE F.
           IF N = 1,5
               DISPLAY "P213 OK"
           ELSE
               DISPLAY "P213 FAIL".
           EXIT PROGRAM.
       END PROGRAM P213HDR.
      *>--- test
      *> id: 1985-SR-III_2-p230
      *> rules: [1985-SR-III.2-p230]
      *> portable: unverified
      *>---
      *> §1985:III.2 p230 ((section preamble)). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1641 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P230NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           REPLACE =BUMP= BY ==ADD 1 TO N==.
       P-MAIN.
           BUMP.
           DISPLAY "P230 NEG ACCEPTED " N.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-III_2-p275
      *> rules: [1985-SR-III.2-p275]
      *> portable: unverified
      *>---
      *> §1985:III.2 p275 ((section preamble)). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECT85.
      * 1985 III.2 Section / Section Header / Segment-Number: sections
      * of zero, one and two paragraphs; both Environment Division
      * section headers; one- and two-digit segment-numbers.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTIONS.
       SOURCE-COMPUTER. X.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G05SECT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR         PIC X.
       WORKING-STORAGE SECTION.
       01  C          PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM S-ZERO.
           PERFORM S-ONE.
           PERFORM S-TWO.
           PERFORM S-SEG.
           DISPLAY "C=" C.
           STOP RUN.
       S-ZERO SECTION.
       S-ONE SECTION 5.
       O1.
           ADD 1 TO C.
       S-TWO SECTION 7.
       T1.
           ADD 1 TO C.
       T2.
           ADD 1 TO C.
       S-SEG SECTION 50.
       G1.
           ADD 1 TO C.
      *>--- test
      *> id: 1985-SR-III_2-p279
      *> rules: [1985-SR-III.2-p279]
      *> portable: unverified
      *>---
      *> §1985:III.2 p279 ((section preamble)). A refusal: the rule
      *> forbids line 36 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6819 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECT85.
      * 1985 III.2 Section / Section Header / Segment-Number: sections
      * of zero, one and two paragraphs; both Environment Division
      * section headers; one- and two-digit segment-numbers.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G05SECT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR         PIC X.
       WORKING-STORAGE SECTION.
       01  C          PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM S-ZERO.
           PERFORM S-ONE.
           PERFORM S-TWO.
           PERFORM S-SEG.
           DISPLAY "C=" C.
           STOP RUN.
       S-ZERO SECTION.
       S-ONE SECTION 5.
       O1.
           ADD 1 TO C.
       S-TWO SECTION 7.
       T1.
           ADD 1 TO C.
       T2.
           ADD 1 TO C.
       S-SEG SECTION 100.
       G1.
           ADD 1 TO C.
      *>--- test
      *> id: 1985-SR-III_2-p295
      *> rules: [1985-SR-III.2-p295]
      *> accept: [85]
      *>---
      *> §1985:III.2 p295 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       REPLACE ==WHO== BY =="REPLACE-FIRST"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCRP85.
      * 1985 III.2 Source Program: commences with a REPLACE statement.
       PROCEDURE DIVISION.
       P1.
           DISPLAY WHO.
           EXIT PROGRAM.
       END PROGRAM SRCRP85.
      *>--- test
      *> id: 1985-SR-III_2-p44
      *> rules: [1985-SR-III.2-p44]
      *> accept: [85]
      *>---
      *> §1985:III.2 p44 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-III.2-p44: condition-1 of a general format is a simple
      * condition, optionally parenthesized, or a combined condition.
      * Expect: K1 OK / K2 OK / K3 OK / K4 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P44CN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9 VALUE 1.
       01  B   PIC 9 VALUE 2.
       01  C   PIC 9 VALUE 5.
       01  N   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P0.
           IF A = 1 DISPLAY "K1 OK" ELSE DISPLAY "K1 BAD".
           IF ((A = 1)) DISPLAY "K2 OK" ELSE DISPLAY "K2 BAD".
           IF (A = 1) AND (B = 3 OR C = 5) AND NOT B = 9
               DISPLAY "K3 OK" ELSE DISPLAY "K3 BAD".
           PERFORM UNTIL (N > 2 AND A = 1) OR B = 0
               ADD 1 TO N
           END-PERFORM.
           IF N = 3 DISPLAY "K4 OK" ELSE DISPLAY "K4 BAD".
           EXIT PROGRAM.
       END PROGRAM P44CN.
      *>--- test
      *> id: 1985-SR-III_2-p45
      *> rules: [1985-SR-III.2-p45]
      *> accept: [85]
      *>---
      *> §1985:III.2 p45 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-III.2-p45: a condition-name in a general format is a
      * reference with qualifiers and subscripts as required for
      * uniqueness. Expect: N1 OK / N2 OK / N3 OK / N4 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P45NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  FLG  PIC 9 VALUE 1.
               88  IS-SET VALUE 1.
       01  GB.
           05  FLG  PIC 9 VALUE 0.
               88  IS-SET VALUE 1.
       01  T.
           05  E OCCURS 3 TIMES.
               10  V  PIC 9.
                   88  ON-V VALUE 7.
       PROCEDURE DIVISION.
       P0.
           MOVE 0 TO V (1) V (3).
           MOVE 7 TO V (2).
           IF IS-SET OF GA DISPLAY "N1 OK" ELSE DISPLAY "N1 BAD".
           IF NOT IS-SET OF FLG OF GB
               DISPLAY "N2 OK" ELSE DISPLAY "N2 BAD".
           IF ON-V (2) AND NOT ON-V OF E OF T (3)
               DISPLAY "N3 OK" ELSE DISPLAY "N3 BAD".
           IF ON-V OF T (2) DISPLAY "N4 OK" ELSE DISPLAY "N4 BAD".
           EXIT PROGRAM.
       END PROGRAM P45NM.
      *>--- test
      *> id: 1985-SR-III_2-p69
      *> rules: [1985-SR-III.2-p69]
      *> portable: unverified
      *>---
      *> §1985:III.2 p69 ((section preamble)). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2024 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNSUB.
      * III.2 p69: DEPENDING ON data-name-1 is a data-name: it must not
      * be subscripted. Only that operand differs from dn-ok.cob.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  CNT         PIC 9 OCCURS 2 TIMES.
       01  T.
           05  E           PIC X OCCURS 1 TO 5 DEPENDING ON CNT(1).
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDE" TO T.
           DISPLAY "T=" T.
           STOP RUN.
