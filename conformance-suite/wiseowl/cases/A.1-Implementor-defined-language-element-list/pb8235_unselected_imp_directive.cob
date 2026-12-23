      *>--- conformance-case
      *> id: pb8235_unselected_imp_directive
      *> rules: [DOC-A.1-30, 2014-DOC-A.1-28, 2002-DOC-B.1-28,
      *>    2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8235, the determination DOC-A.1-30: IMP is a
      *> compiler-directive word "reserved for use by the
      *> implementor" (§2023:7.3.3 SR9; §2014:7.3.2 SR9; §2002:7.2.2
      *> SR9), and WiseOwl COBOL defines no IMP directive. A >>IMP
      *> line on a selected path is refused
      *> (w59h-imp-directive-undefined). In text a
      *> conditional-compilation directive leaves out it is accepted
      *> and does nothing, as its syntax is the implementor's to
      *> define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235M.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IMP VENDOR-OPTION
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
