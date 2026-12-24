      *>--- conformance-case
      *> id: 2014-SR-6_4_1-p3-2-control
      *> rules: [2014-SR-6.4.1-p3, 2002-SR-6.3.1-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-6_4_1-p3-2:
      *> the same program without the violation.
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. D03PK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(5) VALUE "AB"""-
    "CD".
PROCEDURE DIVISION.
    DISPLAY X
STOP RUN.
