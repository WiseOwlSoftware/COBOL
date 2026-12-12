      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XI_2_3_2
      *> rules: [1985-FMT-XI.2.3.2]
      *> accept: [85]
      *>---
      *> §1985:XI.2.3.2 (THE FILE CONTROL ENTRY). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           EXIT PROGRAM.
       IN-SEC SECTION.
       IN-1.
           MOVE "CCC" TO SORT-REC.
           RELEASE SORT-REC.
           MOVE "AAA" TO SORT-REC.
           RELEASE SORT-REC.
           MOVE "BBB" TO SORT-REC.
           RELEASE SORT-REC.
       OUT-SEC SECTION.
       OUT-1.
           RETURN SORT-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               DISPLAY SORT-KEY
               GO TO OUT-1.
       END PROGRAM SRTSEL.
      *>--- test
      *> id: pb5587-sort-merge-assign-figurative-and-list
      *> rules: [1985-FMT-XI.2.3.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5587. §1985:XI.2.3.2 prints SELECT file-name-1
      *> ASSIGN TO {implementor-name-1 | literal-1} ... with the
      *> ellipsis, and §1985:XI.2.3.3 SR2 restricts only what may
      *> follow the ASSIGN clause: no rule says literal-1 is not a
      *> figurative constant or that the list has one operand. So
      *> "A figurative constant may be used whenever 'literal' appears
      *> in a format" (§1985:IV.4.2.2.2.3 GRL2.3), and a numeric
      *> literal is no more refused: the generic literal-1 admits it
      *> where VII.2.3.3 SR3 says "nonnumeric". The three sort
      *> files below are legal at 85. The sorts return AAA BBB CCC
      *> (the ascending key order, §1985:XI.4.4.4 GR2a); a
      *> compiler that refuses either entry fails.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5587SM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO SPACE.
           SELECT SF2 ASSIGN TO "W1" "W2".
           SELECT SF3 ASSIGN TO 123.
       DATA DIVISION.
       FILE SECTION.
       SD  SF1.
       01  SREC1 PIC X(3).
       SD  SF2.
       01  SREC2 PIC X(3).
       SD  SF3.
       01  SREC3 PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF1 PIC X VALUE "N".
       01  EOF2 PIC X VALUE "N".
       01  EOF3 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT SF1 ON ASCENDING KEY SREC1
               INPUT PROCEDURE IS IN1
               OUTPUT PROCEDURE IS OUT1.
           SORT SF2 ON ASCENDING KEY SREC2
               INPUT PROCEDURE IS IN2
               OUTPUT PROCEDURE IS OUT2.
           SORT SF3 ON ASCENDING KEY SREC3
               INPUT PROCEDURE IS IN3
               OUTPUT PROCEDURE IS OUT3.
           EXIT PROGRAM.
       IN1 SECTION.
       IN1-1.
           MOVE "CCC" TO SREC1.
           RELEASE SREC1.
           MOVE "AAA" TO SREC1.
           RELEASE SREC1.
           MOVE "BBB" TO SREC1.
           RELEASE SREC1.
       OUT1 SECTION.
       OUT1-1.
           RETURN SF1 AT END MOVE "Y" TO EOF1.
           IF EOF1 = "N"
               DISPLAY "1 " SREC1
               GO TO OUT1-1.
       IN2 SECTION.
       IN2-1.
           MOVE "CCC" TO SREC2.
           RELEASE SREC2.
           MOVE "AAA" TO SREC2.
           RELEASE SREC2.
           MOVE "BBB" TO SREC2.
           RELEASE SREC2.
       OUT2 SECTION.
       OUT2-1.
           RETURN SF2 AT END MOVE "Y" TO EOF2.
           IF EOF2 = "N"
               DISPLAY "2 " SREC2
               GO TO OUT2-1.
       IN3 SECTION.
       IN3-1.
           MOVE "CCC" TO SREC3.
           RELEASE SREC3.
           MOVE "AAA" TO SREC3.
           RELEASE SREC3.
           MOVE "BBB" TO SREC3.
           RELEASE SREC3.
       OUT3 SECTION.
       OUT3-1.
           RETURN SF3 AT END MOVE "Y" TO EOF3.
           IF EOF3 = "N"
               DISPLAY "3 " SREC3
               GO TO OUT3-1.
       END PROGRAM P5587SM.
      *>--- test
      *> id: pb5587-sort-merge-assign-numeric-2002
      *> rules: [1985-FMT-XI.2.3.2]
      *>---
      *> kb/Work PB5587. From COBOL-2002 literal-1 of the ASSIGN
      *> clause "shall be an alphanumeric literal" (§2002:12.3.4.2
      *> SR4), the sort-merge entry included; a numeric literal is
      *> refused with COBOL2645 at 2002 and later, where 85 sorts
      *> (pb5587-sort-merge-assign-figurative-and-list).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5587NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO 123.
       DATA DIVISION.
       FILE SECTION.
       SD  SF1.
       01  SREC1 PIC X(3).
       PROCEDURE DIVISION.
       M-1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XI_2_3_1-p1
      *> rules: [1985-GR-XI.2.3.1-p1]
      *> portable: unverified
      *>---
      *> §1985:XI.2.3.1 p1 (THE FILE CONTROL ENTRY). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2636 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X11L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "x11x.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF.
       01 XR PIC X.
       SD SF.
       01 SR PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P-0.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "SORTED".
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "Z" TO SR. RELEASE SR.
       OUT-P SECTION.
       OUT-1.
           RETURN SF AT END DISPLAY "END".
           DISPLAY "GOT " SR.
