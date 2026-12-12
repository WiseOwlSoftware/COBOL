      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5290-cd-record-comp-size-at-85
      *> rules: [1985-SR-XIV.2.2.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5290. X(83) + 9(8) COMP is 83 + 8 = 91 standard data
      *> format characters (§1985:IV.4.3.4), not the 87 §1985:XIV.2.2.3
      *> SR5 requires of the record after an input CD, whatever storage
      *> the COMP item takes. Refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5290NEG.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CI FOR INPUT
           STATUS KEY IS CI-ST.
       01  R1.
           02 R1-A PIC X(83).
           02 R1-B PIC 9(8) COMP.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5290-cd-record-standard-data-format-size
      *> rules: [1985-SR-XIV.2.2.3-5, 1985-SR-XIV.2.2.3-14]
      *> accept: [85]
      *>---
      *> kb/Work PB5290. §1985:XIV.2.2.3 SR5: the record after an input CD
      *> "must describe a record of exactly 87 standard data format
      *> characters", and SR14 33 for an input-output CD; "The size of an
      *> elementary data item or a group item is the number of characters
      *> in standard data format of the item" (§1985:IV.4.3.4), so a
      *> COMP item counts its digits, not the storage it occupies.
      *> X(79) + 9(8) COMP is 79 + 8 = 87 characters, and X(29) + 9(4)
      *> COMP is 29 + 4 = 33: both CDs are legal, and the program runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5290OK.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CI FOR INPUT
           STATUS KEY IS CI-ST.
       01  R1.
           02 R1-A PIC X(79).
           02 R1-B PIC 9(8) COMP.
       CD TCD FOR I-O
           STATUS KEY IS TSTAT.
       01  R2.
           02 R2-A PIC X(29).
           02 R2-B PIC 9(4) COMP.
       PROCEDURE DIVISION.
       P1.
           MOVE "AB" TO CI-ST.
           DISPLAY CI-ST.
           EXIT PROGRAM.
       END PROGRAM PB5290OK.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-6
      *> rules: [1985-SR-XIV.2.2.3-6]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR6 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985
      *> audit's drafts pass (a draft that mismatched on an older build,
      *> re-run to MATCH with its expectation unchanged, witnesses-85g)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDUNIQ.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS CQ
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS EK.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-7
      *> rules: [1985-SR-XIV.2.2.3-7]
      *> accept: [85]
      *>---
      *> §1985:XIV.2.2.3 SR7 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORDER.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           SYMBOLIC DESTINATION IS CD-DEST
           STATUS KEY IS CD-STAT
           DESTINATION TABLE OCCURS 2 TIMES
           TEXT LENGTH IS CD-LEN
           ERROR KEY IS CD-ERR
           DESTINATION COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CD OK".
           EXIT PROGRAM.
       END PROGRAM CDORDER.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-8
      *> rules: [1985-SR-XIV.2.2.3-8]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR8 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 5 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDTEST.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD CD-OUT FOR OUTPUT.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     STOP RUN.
      *>--- test
      *> id: 1985-SR-XIV_2_2_3-9
      *> rules: [1985-SR-XIV.2.2.3-9]
      *> portable: unverified
      *>---
      *> §1985:XIV.2.2.3 SR9 (THE COMMUNICATION DESCRIPTION ENTRY). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01  OUT-REC-1.
           05  OUT-DEST-COUNT PIC 9(4) VALUE 1.
           05  FILLER         PIC X(19).
       01  OUT-REC-2.
           05  OUT-ALL        PIC X(23) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5290-cd-later-record-condition-value
      *> rules: [1985-SR-XIV.2.2.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5290. §1985:XIV.2.2.3 SR9: after an output CD "only the
      *> first redefinition may contain VALUE clauses"; a condition-name
      *> entry is a VALUE clause (and SR5 and SR14 say the same of the
      *> input and input-output CD), so an 88 in the second record is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5290NEG2.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CO FOR OUTPUT
           STATUS KEY IS CO-ST.
       01  R1.
           02 R1-A PIC X(10).
       01  R2.
           02 R2-A PIC X(10).
           02 R2-ST PIC XX.
              88 R2-OK VALUE "00".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
