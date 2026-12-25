      *>--- conformance-case
      *> id: same-position-with-another-length-is-another-type-control
      *> rules: [GR-8.5.3.1-p5, 2014-GR-8.5.3-p5, 2002-GR-8.5.3-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> same-position-with-another-length-is-another-type: G1 of N1 and
      *> G1 of N2 start at the same position and have the same length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OTHLEN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  G1.
               10  G1A.
                   15  X1 PIC X(2).
               10  X2 PIC X(2).
           05  G2.
               10  X3 PIC X(4).
       01  N1 TYPE T.
       01  N2 TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO X1 OF N1.
           MOVE "CD" TO X2 OF N1.
           MOVE "WX" TO X1 OF N2.
           MOVE "YZ" TO X2 OF N2.
           MOVE "1234" TO X3 OF N2.
           MOVE G1 OF N1 TO G1 OF N2.
           DISPLAY X1 OF N2 X2 OF N2 X3 OF N2.
           STOP RUN.
