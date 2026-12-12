      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4604-clause-keyword-at-the-entry-name-slot
      *> rules: [SR-13.16.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4604, the OVER-REJECTION GUARD for the entry-name slot.  A reserved word at the slot is refused as a
      *> name only when it is no clause: 13.16.3 SR4 makes the entry-name clause optional (cite.py --check 13.16.3
      *> "If no entry-name clause is specified" -> OK, the entry is a filler), so USAGE and VALUE below begin the
      *> entry's first clause and PIC the next entry's.  Every one is a legal unnamed item of the 13.16.2 Format 1
      *> general format and must keep compiling.  The word that follows a name (W-N MOVE) is another matter: it stays
      *> "not a clause" (pb2533-data-entry-reserved-word-clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 USAGE DISPLAY PIC X(2) VALUE "OK".
          05 PIC X VALUE "!".
          05 VALUE "?" PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W-G
           EXIT PROGRAM.
       END PROGRAM PB4604D.
      *>--- test
      *> id: pb1280-redefines-after-global
      *> rules: [SR-13.16.3-4, SR-13.18.44.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1280 - SR1 - REDEFINES written after GLOBAL, on a group entry.
      *>   cite.py --check 13.18.44.3 "The REDEFINES clause shall immediately follow the entry-name clause" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B GLOBAL REDEFINES A.
          05 B1 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb1280-redefines-after-picture
      *> rules: [SR-13.16.3-4, SR-13.18.44.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1280 - SR1 - REDEFINES written after PICTURE.
      *>   cite.py --check 13.18.44.3 "The REDEFINES clause shall immediately follow the entry-name clause" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 B PIC X(4) REDEFINES A.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb518_clause_placement_legal
      *> rules: [SR-13.16.3-5, SR-13.18.8.3-1, SR-13.18.22.3-1, SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3, 1985-SR-VI.5.6.3-4, 1985-SR-X.4.3.3-2, 1985-SR-X.4.3.3-3]
      *> accept: [85]
      *>---
      *> ISO/IEC 1989:2023 - the LEGAL placements of the data-description clauses the clause-placement screen
      *> governs (kb/Work PB507 / PB512 / PB518 / PB519), each at the edition that introduced it (all 85-era):
      *>   F-REC  GLOBAL on a level-1 FILE SECTION record - 13.18.27.3 SR1 b) admits "a data description entry
      *>          whose level-number is 1 that is specified in the file, working-storage, local-storage, or
      *>          linkage section". Before the screen the registration scan never read the FILE SECTION, so the
      *>          contained program's reference to F-REC was UNDEFINED (COBOL1639) - legal source rejected.
      *>   W-GLB  GLOBAL on a level-1 working-storage entry (13.16.3 SR6 / SR7).
      *>   X-ANC  EXTERNAL on the redefines ANCHOR (13.16.3 SR5 forbids it only on the entry that ALSO says
      *>          REDEFINES). 13.18.22.4 GR1: the record is external, and X-RED shares its storage, so the value
      *>          stored through X-RED is the one PB518CLX sees through its own X-ANC.
      *>   N-BWZ  BLANK WHEN ZERO on an elementary numeric display item without 'S' (13.18.8.3 SR1/SR2); a zero
      *>          store sets it to all spaces (13.18.8.4 GR1).
      *>   A-JUS  JUSTIFIED on an elementary alphanumeric item (13.18.32.3 SR1/SR3); "AB" is right-justified
      *>          into five positions, space-filled on the left.
      *> Expected, derived from the rules above: W=GLB R=FILREC / X=1234 / N=[   ] J=[   AB]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518CLP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb518clp.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC IS GLOBAL      PIC X(6).
       WORKING-STORAGE SECTION.
       01  W-GLB IS GLOBAL      PIC X(3) VALUE "GLB".
       01  X-ANC IS EXTERNAL    PIC X(4).
       01  X-RED REDEFINES X-ANC PIC 9(4).
       01  N-BWZ                PIC 9(3) BLANK WHEN ZERO.
       01  A-JUS                PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "FILREC" TO F-REC
           MOVE 1234 TO X-RED
           MOVE 0 TO N-BWZ
           MOVE "AB" TO A-JUS
           CALL "PB518CLI"
           CALL "PB518CLX"
           DISPLAY "N=[" N-BWZ "] J=[" A-JUS "]"
           CLOSE F
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518CLI.
       PROCEDURE DIVISION.
       CLI-PARA.
           DISPLAY "W=" W-GLB " R=" F-REC
           EXIT PROGRAM.
       END PROGRAM PB518CLI.
       END PROGRAM PB518CLP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518CLX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-ANC IS EXTERNAL    PIC X(4).
       PROCEDURE DIVISION.
       CLX-PARA.
           DISPLAY "X=" X-ANC
           EXIT PROGRAM.
       END PROGRAM PB518CLX.
      *>--- test
      *> id: pb518-external-fd-filler-record
      *> rules: [SR-13.16.3-7]
      *> portable: unverified
      *>---
      *> ISO 13.16.3 SR7, its second half: "The data-name format of the entry-name clause shall be specified
      *> ... for record descriptions associated with a file description entry that contains the EXTERNAL or
      *> GLOBAL clause." The record below is FILLER. Accepted with no diagnostic before (kb/Work PB518).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518EFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb518eff.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  FILLER PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
