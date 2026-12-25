      *>--- conformance-case
      *> id: eight-subscripts-85-control
      *> rules: [1985-SR-VI.1.3.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.1.3.4: "One through seven subscripts are permitted in
      *> level 2." The control of eight-subscripts-85: the reference to
      *> A8 has seven subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBS8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
        02 A1 OCCURS 2.
         03 A2 OCCURS 2.
          04 A3 OCCURS 2.
           05 A4 OCCURS 2.
            06 A5 OCCURS 2.
             07 A6 OCCURS 2.
              08 A7 OCCURS 2.
                09 A8 PIC X.
       01  W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "Z" TO T.
           MOVE A8 (1 2 1 2 1 2 1) TO W.
           DISPLAY W.
           STOP RUN.
