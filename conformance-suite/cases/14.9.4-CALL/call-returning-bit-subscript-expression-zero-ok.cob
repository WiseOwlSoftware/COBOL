      *>--- conformance-case
      *> id: call-returning-bit-subscript-expression-zero-ok
      *> rules: [SR-14.9.4.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of call-returning-bit-subscript-expression-zero:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBZM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CRBZS" RETURNING BT (3 - 2)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRBZS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE B"11110000" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM CRBZS.
       END PROGRAM CRBZM.
