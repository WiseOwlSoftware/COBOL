      *>--- conformance-case
      *> id: w85_pb7151_pin_write_feature
      *> rules: [1985-SR-VII.4.7.3-6, 2014-GR-14.9.47.3-22,
      *>    2014-DOC-A.1-170, 2014-DOC-A.1-204, 2014-GR-8.3.1.1.2.7-p1,
      *>    GR-8.3.2.3.8-p1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *> output-file: {name: w85pb7151.prt,
      *>     expected: w85_pb7151_pin_write_feature.exp}
      *>---
      *> kb/Work PB7151: NOT PORTABLE. The row is implementor-only (the
      *> refuter upheld it): "When mnemonic-name-1 is specified, the
      *> name is associated with a particular feature specified by the
      *> implementor" (§1985:VII.4.7.3 SR6), and the feature reaches
      *> the program only through an implementor-name.
      *> This test pins WiseOwl's own features (docs/conformance
      *> DOC-A.1-190, DOC-A.1-221 and DOC-A.1-222): the feature-names
      *> are C01 and CSP, used only as a WRITE's ADVANCING operand. C01
      *> skips to channel 1, the top of the next page, exactly the
      *> ADVANCING PAGE advance of the same statement; a file whose
      *> first WRITE advances a page begins with a form feed, since the
      *> OPEN leaves the medium at the top of the first page and writes
      *> nothing (DOC-A.1-130). CSP suppresses spacing, a zero-line
      *> advance, exactly ADVANCING 0's overprint: AFTER writes a bare
      *> carriage return and then the record, the return written only
      *> while a line is open (docs/conformance section 4, ADVANCING 0
      *> is an overprint). A plain WRITE is AFTER ADVANCING 1 LINE
      *> (section 4, a WRITE without the ADVANCING phrase), and a
      *> record sequential print file with no LINAGE clause keeps a
      *> fixed-length record whole and ends its lines with LF on every
      *> host (DOC-A.1-146 (c')); the CLOSE ends the open line.
      *> Expected: the file is form feed, AAAA, carriage return, BBBB,
      *> LF, CCCC, LF; each operation's status is 00. Each leg can
      *> fail: C01 written as a line advance, or as nothing, loses the
      *> form feed; CSP written as a line advance puts an LF where the
      *> carriage return stands, or as nothing joins AAAABBBB; a
      *> mnemonic refused at the WRITE fails the compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PWRF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE
           CSP IS NO-SPACE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "w85pb7151.prt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PRT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  PRT-STATUS PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRT-FILE.
           DISPLAY "OPEN  " PRT-STATUS.
           MOVE "AAAA" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING TOP-PAGE.
           DISPLAY "C01   " PRT-STATUS.
           MOVE "BBBB" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING NO-SPACE.
           DISPLAY "CSP   " PRT-STATUS.
           MOVE "CCCC" TO PRT-REC.
           WRITE PRT-REC.
           DISPLAY "PLAIN " PRT-STATUS.
           CLOSE PRT-FILE.
           DISPLAY "CLOSE " PRT-STATUS.
           STOP RUN.
