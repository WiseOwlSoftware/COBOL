      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-4
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.1 SR4 (Uniqueness of Reference). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6862 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-NAME PIC X VALUE "A" GLOBAL.
       01  GRP.
           02  DUP-NAME PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           DISPLAY GRP.
           STOP RUN.
      *>--- test
      *> id: pb5427-external-record-name-reused-nested
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5427 - the EXTERNAL half of §1985:IV.4.3.8.1 SR4: "the same data-name must not be used as the name of an
      *>   external record and as the name of any other external data item described in any program contained within or
      *>   containing the program which describes that external data record" (cite.py: OK); from COBOL-2002 the reach is
      *>   "the run unit" (§2023:8.4.2.1, cite.py: OK), which holds this nested pair too. EXR is the external record of
      *>   NEST5427 and the name of an item subordinate to the external record OTHER-EXT of the contained NEST5427I, so a
      *>   program that accepts it binds the two EXRs to different external areas. The refused line is 28.
      *>   conformance:pb5427-external-record-name-shared-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST5427.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           CALL "NEST5427I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEST5427I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM NEST5427I.
       END PROGRAM NEST5427.
      *>--- test
      *> id: pb5427-external-record-name-reused-sibling
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5427 - the REACH of the EXTERNAL half of the name rule. §1985:IV.4.3.8.1 SR4 bounds it to the programs
      *>   "contained within or containing" the one that describes the external record, so two programs side by side (SIB5427A
      *>   and SIB5427B, neither containing the other) escape it at --std 85: conformance:pb5427-external-record-name-reused-
      *>   sibling-85 is that program accepted. From COBOL-2002 the text says "described in the run unit" (§2023:8.4.2.1,
      *>   cite.py: OK on "The same name shall not be used both as the name of an external record and as the name of any other
      *>   external data item described in the run unit"), and the compilation group is the part of the run unit a compiler
      *>   sees, so the same two programs are refused there at the subordinate EXR of SIB5427B (line 28).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIB5427A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM SIB5427A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIB5427B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           STOP RUN.
       END PROGRAM SIB5427B.
      *>--- test
      *> id: pb5427-external-record-name-reused-sibling-85
      *> rules: [1985-SR-IV.4.3.8.1-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5427 - the ACCEPTED side of conformance:pb5427-external-record-name-reused-sibling: at --std 85 the
      *>   external record EXR of SBL5427A and the item EXR subordinate to the external record OTHER-EXT of SBL5427B are
      *>   in two programs neither of which contains the other, and §1985:IV.4.3.8.1 SR4 reaches only "any program contained
      *>   within or containing the program which describes that external data record" (cite.py: OK). The program only
      *>   translates and runs to STOP RUN, so its .out is empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBL5427A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXR EXTERNAL PIC X.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM SBL5427A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBL5427B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-EXT EXTERNAL.
           05  EXR PIC X.
       PROCEDURE DIVISION.
       Q1.
           EXIT PROGRAM.
       END PROGRAM SBL5427B.
