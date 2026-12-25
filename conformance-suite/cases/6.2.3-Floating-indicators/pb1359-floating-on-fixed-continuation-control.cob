      *>--- conformance-case
      *> id: pb1359-floating-on-fixed-continuation-control
      *> rules: [SR-6.2.3.2-5, 2014-SR-6.2.2.1-5, 2002-SR-6.1.2.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1359-floating-on-fixed-continuation:
      *> the continuation line has the fixed indicator alone. The
      *> control marks it, because that indicator is obsolete at 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(80) VALUE "AB
<<    -    "CDEF".
       01 N PIC N(4) VALUE N"AB"-
           "CD".
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
