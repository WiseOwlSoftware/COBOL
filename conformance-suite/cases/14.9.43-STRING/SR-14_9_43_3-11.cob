      *>--- conformance-case
      *> id: SR-14_9_43_3-11
      *> rules: [SR-14.9.43.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR11 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  SRC-GRP.
000600     05  SRC-A   PIC X(3) VALUE "ABC".
000700     05  SRC-B   PIC X(3) VALUE "DEF".
000800 01  DELIM-GRP.
000900     05  DELIM   PIC X VALUE "*".
001000 01  SRC2        PIC X(5) VALUE "GH*IJ".
001100 01  DEST        PIC X(12).
001200 01  PTR         PIC 99 VALUE 1.
       01  PTR-E PIC Z9.
001300 PROCEDURE DIVISION.
001400     MOVE SPACES TO DEST
001500     STRING SRC-GRP DELIMITED BY SIZE
001600            SRC2 DELIMITED BY DELIM-GRP
001700       INTO DEST WITH POINTER PTR
001800     END-STRING
001900     DISPLAY "[" DEST "]"
           MOVE PTR TO PTR-E
002000     DISPLAY PTR-E
002100     STOP RUN.
