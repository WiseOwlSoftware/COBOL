      *>--- conformance-case
      *> id: external-in-a-linkage-record-control
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, 1985-SR-X.4.5.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of external-in-a-linkage-record: the same program
      *> without the EXTERNAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M28XKC" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XKC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-R PIC X(3).
       PROCEDURE DIVISION USING L-R.
       SUB-P.
           DISPLAY L-R.
           EXIT PROGRAM.
       END PROGRAM M28XKC.
       END PROGRAM M28XK.
