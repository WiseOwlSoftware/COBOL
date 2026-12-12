      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XV_3_2_3-3
      *> rules: [1985-SR-XV.3.2.3-3]
      *>---
      *> §1985:XV.3.2.3 SR3: "Statements appearing outside of the set
      *> of debugging sections must not reference procedure-names
      *> defined within the set of debugging sections." PERFORM
      *> DBG-PARA in MAIN-PARA does; the rule has no PERFORM exception.
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6946): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S3".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       DBG-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           PERFORM DBG-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-4
      *> rules: [1985-SR-XV.3.2.3-4]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR4 (THE USE FOR DEBUGGING STATEMENT). A
      *> refusal: the rule forbids line 11 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2376 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DBGT.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. COMPUTER-X WITH DEBUGGING MODE.
000600 PROCEDURE DIVISION.
000700 DECLARATIVES.
000800 D1 SECTION.
000900     USE FOR DEBUGGING ON P1.
001000 D1-PARA.
001100     GO TO D2-PARA.
001200 D2 SECTION.
001300     USE FOR DEBUGGING ON P2.
001400 D2-PARA.
001500     EXIT.
001600 END DECLARATIVES.
001700 MAIN SECTION.
001800 P1.
001900     DISPLAY "A".
002000 P2.
002100     STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-5
      *> rules: [1985-SR-XV.3.2.3-5]
      *>---
      *> §1985:XV.3.2.3 SR5: "Procedure-names defined within debugging
      *> sections must not appear within USE FOR DEBUGGING statements."
      *> D2's USE FOR DEBUGGING ON D1-PARA names a paragraph of the
      *> debugging section D1.
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6946): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S5".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       D1-PARA.
           EXIT.
       D2 SECTION.
           USE FOR DEBUGGING ON D1-PARA.
       D2-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-6
      *> rules: [1985-SR-XV.3.2.3-6]
      *>---
      *> §1985:XV.3.2.3 SR6: "Any given identifier, cd-name, file-name,
      *> or procedure-name may appear in only one USE FOR DEBUGGING
      *> statement and may appear only once in that statement." The
      *> statement below names the procedure-name P1 twice.
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6335): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S6".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1 P1.
       D1-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-7
      *> rules: [1985-SR-XV.3.2.3-7]
      *>---
      *> §1985:XV.3.2.3 SR7: "The ALL PROCEDURES phrase can appear only
      *> once in a program." The statement below writes it twice (the
      *> format's ellipsis admits the repetition syntactically).
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6947): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S7".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES ALL PROCEDURES.
       D1-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-8
      *> rules: [1985-SR-XV.3.2.3-8]
      *>---
      *> §1985:XV.3.2.3 SR8: "When the ALL PROCEDURES phrase is
      *> specified, procedure-name-1 must not be specified in any USE
      *> FOR DEBUGGING statement." D1 specifies ALL PROCEDURES and D2
      *> names the procedure-name P1.
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6947): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S8".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       D1-PARA.
           EXIT.
       D2 SECTION.
           USE FOR DEBUGGING ON P1.
       D2-PARA.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-9
      *> rules: [1985-SR-XV.3.2.3-9]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR9 (THE USE FOR DEBUGGING STATEMENT). A
      *> refusal: the rule forbids line 22 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL5092 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  DET-AMT COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON DET-AMT.
       DBG-PARA.
           DISPLAY DEBUG-NAME.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
