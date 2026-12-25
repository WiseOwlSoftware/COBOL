      *>--- conformance-case
      *> id: value-numeric-literal-without-picture-ok
      *> rules: [SR-13.16.3-9, 2014-SR-13.16.2-9,
      *>    2002-SR-13.14.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR9 (§2014:13.16.2 SR9, §2002:13.14.2 SR9): "The
      *> PICTURE clause may be omitted for an elementary item when an
      *> alphanumeric, boolean, or national literal" is specified in its
      *> VALUE clause; W has the
      *> numeric literal 5, and its PICTURE clause.
      *> The control of value-numeric-literal-without-picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06VNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
