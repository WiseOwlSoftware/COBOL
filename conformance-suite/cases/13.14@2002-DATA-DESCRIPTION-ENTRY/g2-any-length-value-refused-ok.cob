      *>--- conformance-case
      *> id: g2-any-length-value-refused-ok
      *> rules: [2002-SR-13.14.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2-any-length-value-refused:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "G2ALVR2-C" USING WA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR2-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L1.
           DISPLAY "L1=" L1
           GOBACK.
       END PROGRAM G2ALVR2-C.
       END PROGRAM G2ALVR-C.
