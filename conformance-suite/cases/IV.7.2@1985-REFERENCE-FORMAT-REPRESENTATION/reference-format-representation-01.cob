      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-continuation-literal-area-a-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "Area A of a continuation line must be blank"
      *> A continuation line whose quotation mark stands in area A is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTAL.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
      - "END".
           STOP RUN.
      *>--- test
      *> id: pb5924-continuation-no-quote-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "the first nonblank character in area B of the continuation line must be a quotation mark"
      *> A continued nonnumeric literal whose continuation line does not begin
      *> with a quotation mark is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTQN.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
      -    END".
           STOP RUN.
      *>--- test
      *> id: pb5924-continuation-quote-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "the first nonblank character in area B of the continuation line must be a quotation mark"
      *> A nonnumeric literal continued to column 72 resumes after the quotation
      *> mark that begins area B of the continuation line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTQL.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
      -    "END".
           EXIT PROGRAM.
       END PROGRAM CONTQL.
      *>--- test
      *> id: pb5924-continuation-word-area-a-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "Area A of a continuation line must be blank"
      *> A continuation line that resumes a word in area A is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTAW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ABCD PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
                                                           DISPLAY WS-AB
      - CD.
           STOP RUN.
      *>--- test
      *> id: pb5924-pseudo-delimiter-one-line-85
      *> rules: [1985-SR-IV.7.2.2-p4]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "Both characters composing the separator"
      *> REPLACE with == ending one line and == beginning the next replaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQEQL.
       PROCEDURE DIVISION.
       P1.
                                                              REPLACE ==
           AAA== BY =="OK"==.
           DISPLAY AAA.
           EXIT PROGRAM.
       END PROGRAM EQEQL.
      *>--- test
      *> id: pb5924-pseudo-delimiter-split-85
      *> rules: [1985-SR-IV.7.2.2-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.2 (cite.py: OK):
      *> "Both characters composing the separator"
      *> An opening == whose two characters straddle a continued line and its
      *> continuation line is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQEQS.
       PROCEDURE DIVISION.
       P1.
                                                               REPLACE =
      -    =AAA== BY =="OK"==.
           DISPLAY AAA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_7_2_3-p1
      *> rules: [1985-SR-IV.7.2.3-p1]
      *> accept: [85]
      *> files: [P12CPY]
      *>---
      *> §1985:IV.7.2.3 p1 (REFERENCE FORMAT REPRESENTATION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P12BL.
      * 1985 IV.7.2.3: a blank line can appear anywhere (here the
      * first line, and inside a statement); IV.7.2.4: comment lines
      * in library text (P12CPY) and inside a statement.
       PROCEDURE DIVISION.

       MAIN-P.
           DISPLAY

      * A COMMENT LINE INSIDE A STATEMENT.
               "1 OK".
           COPY P12CPY.
           EXIT PROGRAM.
       END PROGRAM P12BL.
      *>--- test
      *> id: 1985-SR-IV_7_2_5-p1
      *> rules: [1985-SR-IV.7.2.5-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.7.2.5 p1 (REFERENCE FORMAT REPRESENTATION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11PTA.
      * 1985 IV.7.2.5: the text words and the separator space of
      * pseudo-text may start in either area A or area B. Below,
      * SHOW-IT (pseudo-text-1) and P2 (pseudo-text-2, a paragraph
      * name, an area-A item once placed: XII.2.4 GR9, XII.3.4 GR10)
      * begin in area A (col 8).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X  PIC X(4) VALUE "OK-1".
       01 W-Y  PIC X(4) VALUE "OK-2".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==
       SHOW-IT== BY ==DISPLAY W-X==
                   ==PARA-TWO== BY ==
       P2. DISPLAY W-Y==.
           SHOW-IT.
       PARA-TWO.
           EXIT PROGRAM.
       END PROGRAM P11PTA.
      *>--- test
      *> id: pb5924-pseudo-text-continuation-85
      *> rules: [1985-SR-IV.7.2.5-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.5 (cite.py: OK):
      *> "the normal rules for continuation of lines apply"
      *> A hyphen line inside pseudo-text-2 joins WS-AB and CD into the one
      *> text word WS-ABCD, which DISPLAY then shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ABCD PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==SHOW-IT== BY
                                                         ==DISPLAY WS-AB
      -    CD==.
           SHOW-IT.
           EXIT PROGRAM.
       END PROGRAM PSCL.
      *>--- test
      *> id: pb5924-pseudo-text-continuation-area-a-85
      *> rules: [1985-SR-IV.7.2.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.2.5 (cite.py: OK):
      *> "area A of the line must be blank"
      *> A hyphen line inside pseudo-text with text in area A is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ABCD PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==SHOW-IT== BY
                                                         ==DISPLAY WS-AB
      - CD==.
           SHOW-IT.
           STOP RUN.
