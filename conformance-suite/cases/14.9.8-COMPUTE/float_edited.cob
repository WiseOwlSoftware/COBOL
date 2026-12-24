      *>--- conformance-case
      *> id: float_edited
      *> rules: [GR-14.9.8.4-2, 2014-SR-14.9.7.2-1, 2014-GR-14.9.7.3-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-5, 2014-A.3-16]
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEDT.
      *> A floating-point (FLOAT-LONG) source edited into a numeric-edited
      *> receiver, by MOVE and by COMPUTE (§2002:14.8.24.3 GR4b: "alignment
      *> by decimal point and any necessary zero filling takes place").
      *> The value 123.25 is exact in a binary, decimal or hexadecimal
      *> floating-point format, so the edited result does not rest on the
      *> implementor's float format (§2002:13.16.58.3 GR12).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F USAGE FLOAT-LONG.
       01 WS-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123.25 TO WS-F.
           MOVE WS-F TO WS-E.
           DISPLAY "E=" WS-E.
           COMPUTE WS-E = WS-F + 1.
           DISPLAY "E2=" WS-E.
           STOP RUN.
