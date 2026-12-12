      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: constant_record
      *> rules: [FMT-13.18.15.2]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.15 CONSTANT RECORD clause (2014) — a STRUCTURED
      *> constant: the record's content is its normal initial content
      *> (§2023:13.18.15.4 GR1 — as though the record had been the subject
      *> of INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT), and
      *> the content cannot be modified (§2023:13.18.15.1; SR2's receiving
      *> rejection is the negative twin constant-record-store.cob).
      *> Reads are ordinary: elementary and group DISPLAY, a MOVE
      *> source, and a relation operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KONSTRECP10CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG CONSTANT RECORD.
          05 CFG-TAG  PIC X(4)  VALUE "COBL".
          05 CFG-VER  PIC 9(2)  VALUE 23.
          05 FILLER   PIC X(2)  VALUE "--".
          05 CFG-NAME PIC X(6)  VALUE "KONST".
       01 W-OUT PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "TAG=" CFG-TAG.
           DISPLAY "VER=" CFG-VER.
           DISPLAY "REC=" CFG.
           MOVE CFG-TAG TO W-OUT.
           DISPLAY "MOVED=" W-OUT.
           IF CFG-VER > 20 DISPLAY "REL-OK" END-IF.
           GOBACK.
       END PROGRAM KONSTRECP10CT.
      *>--- test
      *> id: l1c04-constant-record-file-section
      *> rules: [SR-13.18.15.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.15.3 SR1 — a CONSTANT RECORD entry as a FILE SECTION
      *>   record is rejected.
      *>   "The CONSTANT RECORD clause may be specified only in the
      *>     local-storage or
      *>    working-storage sections."
      *>   cite.py --check 13.18.15.3 "The CONSTANT RECORD clause may be
      *>     specified only in
      *>     the local-storage or working-storage sections" -> OK
      *>       §2023:13.18.15.3 SR1 (Syntax rules)
      *> The file section is neither of the two sections SR1 admits, so
      *>   the record below
      *> violates SR1 and nothing else (level 01, no REDEFINES/BASED/ANY
      *>   LENGTH/BWZ/SYNC,
      *> the file is never opened or read). COBOL1549 =
      *>   constant-record-rule, SR1 arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C04B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC CONSTANT RECORD.
          05 F1-TAG PIC X(4) VALUE "COBL".
       WORKING-STORAGE SECTION.
       01 W-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           STOP RUN.
      *>--- test
      *> id: l1c04-constant-record-linkage
      *> rules: [SR-13.18.15.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.15.3 SR1 — a CONSTANT RECORD entry in the LINKAGE
      *>   SECTION is rejected.
      *>   "The CONSTANT RECORD clause may be specified only in the
      *>     local-storage or
      *>    working-storage sections."
      *>   cite.py --check 13.18.15.3 "The CONSTANT RECORD clause may be
      *>     specified only in
      *>     the local-storage or working-storage sections" -> OK
      *>       §2023:13.18.15.3 SR1 (Syntax rules)
      *> The linkage section is neither of the two sections SR1 admits,
      *>   so the entry below
      *> violates SR1 and nothing else (level 01, no REDEFINES/BASED/ANY
      *>   LENGTH/BWZ/SYNC,
      *> never stored into). COBOL1549 = constant-record-rule, "WS/LS
      *>   sections only (SR1)".
      *> Not rejected below 2014 by THIS rule: CONSTANT RECORD is itself a
      *>   2014 construct there (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X VALUE "A".
       LINKAGE SECTION.
       01 LK-CFG CONSTANT RECORD.
          05 LK-TAG PIC X(4) VALUE "COBL".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           GOBACK.
      *>--- test
      *> id: l1c04_constant_record_ws_ls
      *> rules: [SR-13.18.15.3-1]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.15.3 SR1 — CONSTANT RECORD admitted in BOTH
      *>   local-storage and working-storage.
      *>   "The CONSTANT RECORD clause may be specified only in the
      *>     local-storage or
      *>    working-storage sections."
      *>   cite.py --check 13.18.15.3 "The CONSTANT RECORD clause may be
      *>     specified only in
      *>     the local-storage or working-storage sections" -> OK
      *>       §2023:13.18.15.3 SR1 (Syntax rules)
      *> This is the ADMITTING half of SR1; the rejecting half (file /
      *>   linkage sections) is
      *> pinned by negative/l1c04-constant-record-linkage and
      *>   l1c04-constant-record-file-section.
      *> Expected output, from the VALUE clauses of the two constant
      *>   records:
      *>   "WS=WSOK" - the WORKING-STORAGE constant record compiles and
      *>     holds its VALUE.
      *>   "LS=LSOK" - the LOCAL-STORAGE constant record compiles and
      *>     holds its VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CFG CONSTANT RECORD.
          05 WS-TAG PIC X(4) VALUE "WSOK".
       LOCAL-STORAGE SECTION.
       01 LS-CFG CONSTANT RECORD.
          05 LS-TAG PIC X(4) VALUE "LSOK".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WS=" WS-TAG.
           DISPLAY "LS=" LS-TAG.
           GOBACK.
       END PROGRAM L1C04C.
