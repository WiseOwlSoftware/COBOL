      *>--- conformance-case
      *> id: pb5996-g2-external-file-records-disagree
      *> rules: [2002-GR-13.3.4.3-2, 2014-GR-13.4.4.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5996, PB7843 - two elements of one compilation group
      *>   describe the external file XF, one with the record XF-R of 10
      *>   bytes and one with the record XF-S of 100. §2002:13.3.4.3 GR2d:
      *>   "All file description entries shall have the same smallest and
      *>   largest record size" (cite.py: OK), so WiseOwl refuses the
      *>   second entry (line 41) with COBOL6847. The two records are two
      *>   external records of two names (§2002:13.16.20.3 GR3), so GR4,
      *>   which compares the descriptions of one record, says nothing of
      *>   them (pb7843-external-file-record-size-in-equal-areas is its
      *>   case). §2014:13.4.4.3 GR2d is the same text. At 85 the same
      *>   program is refused by §1985:VII.3.8.4 GR2 (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDA5996.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XF5996.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-R PIC X(10).
       PROCEDURE DIVISION.
       P0.
           CALL "FDB5996".
           STOP RUN.
       END PROGRAM FDA5996.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDB5996.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XF5996.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-S PIC X(100).
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM.
       END PROGRAM FDB5996.
