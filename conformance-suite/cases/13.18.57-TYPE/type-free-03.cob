*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1301-strong-type-chain-level
*> rules: [SR-13.18.57.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.57.3 SR6: 'If type-name-1 is described with the STRONG
      *>   phrase, the subject of the entry shall be specified only with level
      *>   number 1 or be subordinate to a type declaration that includes the
      *>   STRONG phrase.' Y TYPE S2 is, by 13.18.57.4 GR1, described with
      *>   TYPE S (STRONG), at level 05 in an ordinary group (kb/Work PB1301).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1301NLV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S TYPEDEF STRONG.
          05 SA PIC X.
          05 SB PIC X.
       01 S2 TYPEDEF TYPE S.
       01 G.
          05 Y TYPE S2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
*>--- test
*> id: pb545-type-file-objref-nested
*> rules: [SR-13.18.57.3-8]
*> portable: unverified
*>---
      *> ISO §2023:13.18.57.3 SR8 - a file-section TYPE whose type holds an object reference, one TYPE level down
      *> "When the TYPE clause is specified in the file section, the description of type-name-1, including
      *> its subordinate data items, shall not contain a data item described with a USAGE OBJECT REFERENCE
      *> clause."
      *> cite.py --check 13.18.57.3 "When the TYPE clause is specified in the file section, the description
      *>   of type-name-1, including its subordinate data items, shall not contain a data item described
      *>   with a USAGE OBJECT REFERENCE clause" -> OK §2023:13.18.57.3 SR8
      *> THE SUBORDINATE ARM, AT DEPTH: FR's type FT holds N, of type OT, whose subordinate OT-R is USAGE
      *> OBJECT REFERENCE (legal in working-storage under a STRONG type declaration). The direct-USAGE
      *> screen (§2023:13.18.60.3 SR15, COBOL1725) never sees OT-R - it is a working-storage declaration - and
      *> the SAME AS twin (§2023:13.18.49.3 SR6, COBOL1556) is a different clause: before kb/Work PB545 this
      *> compiled clean and ran. With OT-R described as PIC X the program compiles clean. TYPEDEF and TYPE
      *> are COBOL 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB545NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB545NEG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR TYPE FT.
       WORKING-STORAGE SECTION.
       01 OT TYPEDEF STRONG.
          05 OT-K PIC X.
          05 OT-R USAGE OBJECT REFERENCE.
       01 FT TYPEDEF STRONG.
          05 FT-K PIC X.
          05 N TYPE OT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
