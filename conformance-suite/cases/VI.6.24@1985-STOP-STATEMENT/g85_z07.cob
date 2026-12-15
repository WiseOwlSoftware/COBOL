      *>--- conformance-case
      *> id: g85_z07
      *> rules: [1985-GR-VI.6.24.4-2]
      *> accept: [85]
      *> source-format: fixed
      *> output-file: {name: G85Z07.DAT, expected: g85_z07.exp}
      *>---
      *> §1985:VI.6.24.4 GR2 - "During the execution of a STOP RUN
      *> statement, an implicit CLOSE statement without any optional
      *> phrases is executed for each file that is in the open mode in
      *> the run unit. Any USE procedures associated with any of
      *> these files are not executed." KEPT-FILE gets three records
      *> and is never closed; G85Z07.DAT must hold all three (24
      *> bytes: fixed-length record sequential, no control
      *> information, docs/conformance/7/DOC-A.1-146.md, one byte a
      *> DISPLAY character, DOC-A.1-31.md; the external form of a
      *> sequential file is the implementor's, so the expected file
      *> pins this implementor determination and the records are
      *> compared as that file). At 85 a lone connector buffers its
      *> records until CLOSE, so no implicit CLOSE leaves the file
      *> empty. SHUT-FILE is closed explicitly. A USE AFTER STANDARD
      *> EXCEPTION procedure for each file DISPLAYs a line that the
      *> run must not show: the run provokes no exception, so the
      *> second sentence of the rule shows only that STOP RUN's
      *> implicit CLOSE runs no such procedure when it succeeds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEPT-FILE ASSIGN TO "G85Z07.DAT".
           SELECT SHUT-FILE ASSIGN TO "G85Z07S.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  KEPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  KEPT-REC  PIC X(8).
       FD  SHUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  SHUT-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-KEPT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON KEPT-FILE.
       USE-KEPT-P.
           DISPLAY "USE PROCEDURE OF KEPT-FILE".
       USE-SHUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SHUT-FILE.
       USE-SHUT-P.
           DISPLAY "USE PROCEDURE OF SHUT-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT KEPT-FILE.
           OPEN OUTPUT SHUT-FILE.
           MOVE "RECORD-1" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "RECORD-2" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "RECORD-3" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "SHUT-REC" TO SHUT-REC.
           WRITE SHUT-REC.
           CLOSE SHUT-FILE.
           DISPLAY "BEFORE STOP RUN".
           STOP RUN.
