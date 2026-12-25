      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric-edited
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-all-literal-numeric-edited-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2: ALL literal, "where the length of
      *> the literal is greater than one", with "a data item that is
      *> numeric or numeric edited is an obsolete feature". N is
      *> numeric edited. The string has the size of N, 1212, and is
      *> moved as a number. §1985:I.1.5.2.3 asks for a warning
      *> mechanism for such an element. The program is legal, runs, and
      *> has the element at the marked line alone.
      *> Fails if the element is reported beside a numeric item only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC ZZ99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "12" TO N.
           DISPLAY R.
           STOP RUN.
