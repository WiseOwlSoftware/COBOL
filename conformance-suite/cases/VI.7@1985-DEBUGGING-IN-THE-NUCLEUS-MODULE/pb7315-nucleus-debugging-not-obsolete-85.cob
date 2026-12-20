      *>--- conformance-case
      *> id: pb7315-nucleus-debugging-not-obsolete-85
      *> rules: [1985-GR-VI.7.3-p1, 1985-SR-VI.7.3-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7315. A debugging line and the WITH DEBUGGING MODE
      *> clause that compiles it are the Nucleus module's at COBOL-85:
      *> "The Nucleus provides a debugging capability consisting of a
      *> compile time switch and debugging lines" (§1985:VI.1.1 p1) and
      *> "Debugging within the Nucleus module provides the user with
      *> debugging lines and a compile time switch for debugging lines"
      *> (§1985:VI.7.1 p1). The obsolete list names the Debug module
      *> alone (§1985:p.XVII-86 item 18), and Appendix B marks obsolete
      *> only the clause "for debugging sections" (§1985:p.XVII-21), so
      *> this program, which has no debugging section, holds no obsolete
      *> element. It must translate and run at 85; with the mode the D
      *> line is compiled (§1985:VI.7.2 p2; it stands after the
      *> OBJECT-COMPUTER paragraph, §1985:VI.7.3 p5), so the trace prints
      *> (a compiler that treated it as a comment line would print only
      *> DONE). The absence of the obsolete-element warning COBOL0903 at
      *> 85 is pinned by the construct catalogue's rows
      *> debugging-line-removed-2014 and debugging-mode-removed-2014
      *> (obsolete from 2002, VersionMatrixTests.ObsoleteMatrix) and by
      *> ObsoleteElementsDriftTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLINEON.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TOTAL           PIC X(3) VALUE "042".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
      D    DISPLAY "TRACE: TOTAL IS " TOTAL.
           DISPLAY "DONE".
           STOP RUN.
