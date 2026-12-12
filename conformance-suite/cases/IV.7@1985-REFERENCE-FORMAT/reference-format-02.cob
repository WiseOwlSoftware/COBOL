      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_7_2-p9
      *> rules: [1985-SR-IV.7.2-p9]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test puts program text past
      *> column 72, and "Area B occupies a finite number of character
      *> positions specified by the implementor" (§1985:C.2 item 7), so
      *> where margin R lies is the implementor's. No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:IV.7.2 p9 (REFERENCE FORMAT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-07.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
      * 1985 IV.7.2 margins and areas: area A = 8-11, area B from
      * 12 to margin R (72); cols 73-80 are past margin R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " A B.
           DISPLAY "2 OK".                                              IGNORED!
          P2. DISPLAY "3 P2".
           EXIT PROGRAM.
       END PROGRAM P09AR.
      *>--- test
      *> id: pb6018-statement-continued-in-area-b-85
      *> rules: [1985-SR-IV.7.2.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). The other side of the rule: the
      *> MOVE's receiver continued on the next line in AREA B is part
      *> of the sentence, and the paragraph-name after the period
      *> begins in area A as it must. MOVE "B" TO A then DISPLAY A
      *> shows B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AREAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           MOVE "B" TO
             A.
       P1.
           DISPLAY A.
           EXIT PROGRAM.
       END PROGRAM AREAB.
      *>--- test
      *> id: pb6018-missing-period-before-section-85
      *> rules: [1985-SR-IV.7.3.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). "The section header must start
      *> in area A" (§1985:IV.7.3.2, cite.py: OK), so S1 SECTION in
      *> area A is the next section header and the MOVE sentence lacks
      *> its period: ONE report, at S1 (it was reported at SECTION, the
      *> MOVE having read S1 as a receiver).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPSECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           MOVE "B" TO A
       S1 SECTION.
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb6011-value-list-continued-in-area-b-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB6011. §1985:IV.7.3.3 (cite.py: OK): "Successive sentences
      *> or entries either begin in area B of the same line" or of the next
      *> line. A condition-name's VALUE list continued in area B is one
      *> entry, an integer of it beginning that line included; the next
      *> entry's 01 begins in area A after the period. B-MID is true for 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLISTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 4.
           88 B-MID VALUE 1 2
               3 THRU 5.
       01  B PIC X VALUE "B".
       PROCEDURE DIVISION.
       P0.
           IF B-MID DISPLAY "MID " B ELSE DISPLAY "OUT " B.
           EXIT PROGRAM.
       END PROGRAM VLISTB.
      *>--- test
      *> id: pb6018-missing-period-after-go-to-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). GO TO P2 is Format 1; P1,
      *> beginning its line in area A and followed by the period, is the
      *> next paragraph-name, never a second procedure-name of Format
      *> 2: ONE report, at P1 (it drew COBOL2172, a Format 2 GO TO
      *> lacking DEPENDING, at the period).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPGOTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           GO TO P2
       P1.
           DISPLAY A.
       P2.
           STOP RUN.
      *>--- test
      *> id: pb6018-missing-period-before-numeric-paragraph-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). A paragraph-name may be all
      *> digits ("With the exception of section-names, paragraph-names,
      *> segment-numbers, and level-numbers, all user-defined words
      *> must contain at least one alphabetic character",
      *> §1985:IV.4.2.2.1.1). 100 begins its line in area A and is
      *> followed by the period, so it is the next paragraph-name,
      *> never a second DISPLAY operand: ONE report, at 100 (it drew
      *> COBOL3735 alone: the DISPLAY read 100 as its second operand).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X"
       100.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb6018-missing-period-before-paragraph-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). So P1, which begins its line in
      *> area A and is followed by the period, is the next
      *> paragraph-name ("The paragraph header or paragraph-name starts
      *> in area A", §1985:IV.7.3.3), and the MOVE sentence lacks its
      *> period: ONE report, at P1. It drew COBOL3735 "'P1' begins in
      *> area A" and COBOL1639 "'P1' is not defined", the MOVE having
      *> read P1 as a second receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           MOVE "B" TO A
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb6018-missing-period-inside-if-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB6018. §1985:IV.7.3.3 (cite.py: OK): "Successive
      *> sentences or entries either begin in area B", and a sentence
      *> is continued "by starting subsequent line(s) in area B"
      *> (§1985:IV.7.2.2, cite.py: OK). A sentence that ends inside a
      *> nested statement: the IF's MOVE would read P1 as a receiver.
      *> P1 begins in area A and is followed by the period, so it is
      *> the next paragraph-name and the IF sentence lacks its period:
      *> ONE report, at P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           IF A = "A" MOVE "B" TO A
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_7_4-p1
      *> rules: [1985-SR-IV.7.4-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.7.4 p1 (REFERENCE FORMAT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.7.4-p1: level-number, space, subject name if any,
      * independent clauses, separator period. Expect: AB12
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DENFRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          02 A PIC X VALUE "A".
          02 VALUE "B" PIC X.
          02 N VALUE 12 PIC 99
             USAGE DISPLAY.
       PROCEDURE DIVISION.
       P1.
           DISPLAY R.
           EXIT PROGRAM.
       END PROGRAM DENFRM.
      *>--- test
      *> id: pb6011-missing-period-before-level-01-85
      *> rules: [1985-SR-IV.7.4-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB6011. §1985:IV.7.4 (cite.py: OK): "The last clause is
      *> always terminated by a separator period", and an entry continued on
      *> a later line goes on in area B (§1985:IV.7.3.3, cite.py: OK:
      *> "Successive sentences or entries either begin in area B"). So the 01
      *> that begins line 6 in area A is the next entry's level-number and
      *> the entry A lacks its period: ONE report, at the 01, where the
      *> period is missing. It drew COBOL3735 "'01' begins in area A" and
      *> four cascades of the VALUE list that read 01 and B as operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A"
       01  B PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY A B.
           STOP RUN.
      *>--- test
      *> id: pb6011-missing-period-condition-range-85
      *> rules: [1985-SR-IV.7.4-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB6011. §1985:IV.7.4 (cite.py: OK): "The last clause is
      *> always terminated by a separator period". A condition-name's
      *> VALUE THRU and a 77 item's VALUE each lose their period before a
      *> level-number that begins its line in area A (§1985:IV.7.4, cite.py:
      *> OK: "Each new data description entry may begin any number of
      *> positions to the right of margin A"): one report at each level-
      *> number, where its period is missing, and nothing else.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPER88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
           88 A-OK VALUE 1 THRU 5
       01  B PIC X.
       77  C PIC 9 VALUE 3
       77  D PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY A B C D.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_7_4-p4
      *> rules: [1985-SR-IV.7.4-p4]
      *> portable: unverified
      *>---
      *> §1985:IV.7.4 p4 (REFERENCE FORMAT). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL3734 there; a compiler that accepts it fails. Placed from
      *> written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.7.4-p4 refusal: FD in area B (column 12).
      * CONTROL: t-level-indicators-85.cob, the one line moved.
      *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLIND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LVLINDF".
           SELECT S ASSIGN TO "LVLINDS".
           SELECT P ASSIGN TO "LVLINDP".
       DATA DIVISION.
       FILE SECTION.
            FD F.
       01 FR PIC X(2).
       SD S.
       01 SR PIC X(2).
       FD P
           REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "SD".
       COMMUNICATION SECTION.
       CD CI FOR INPUT.
       01 CI-R.
           02 CI-Q PIC X(2) VALUE "CD".
           02 FILLER PIC X(85).
       REPORT SECTION.
       RD RP.
       01 DL TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "RD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "FD " W " " CI-Q " RD".
           STOP RUN.
