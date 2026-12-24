      *>--- conformance-case
      *> id: pb7029-feature-mnemonic-write-85
      *> rules: [1985-SR-VI.4.5.3-2, 2014-GR-8.3.1.1.1.16-p1,
      *>    2014-DOC-A.3-31, 2014-FMT-14.9.47.1, 2014-SR-12.3.6.2-6,
      *>    2014-SR-14.9.47.2-16]
      *> accept: [85, 2014]
      *> requires: [2014-A.3-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes C01, an
      *>   implementor-name (§1985:C.2 item 12), and its WRITE
      *>   ADVANCING mnemonic-name "is associated with a particular
      *>   feature specified by the implementor" (§1985:C.2 item 62).
      *> §1985:VI.4.5.3 SR2, "If implementor-name-1 does not reference an external switch, the associated
      *> mnemonic-name may be specified only in the ACCEPT, DISPLAY, SEND, or WRITE statements. A
      *> condition-name cannot be associated with such an implementor-name." The program associates the
      *> implementor-name C01 (the top-of-page feature of a printer) with a mnemonic-name, no
      *> condition-name, and names it in a WRITE ... ADVANCING. The record written, the printed form and
      *> the carriage-control are the implementor's, so the output is not read: the program writes two
      *> lines, one after advancing the mnemonic and one after advancing a line, closes the file and shows
      *> its file status after each operation, which is "00" for a successful operation
      *> (§1985:VII.1.3.5 I-O status). Expected: "00", "00", "00", "00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEATWRITE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "pb7029prt.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PRT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PRT-STATUS PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT-FILE.
           DISPLAY PRT-STATUS.
           MOVE "FIRST LINE" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING TOP-PAGE.
           DISPLAY PRT-STATUS.
           MOVE "NEXT LINE " TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING 1 LINE.
           DISPLAY PRT-STATUS.
           CLOSE PRT-FILE.
           DISPLAY PRT-STATUS.
           STOP RUN.
