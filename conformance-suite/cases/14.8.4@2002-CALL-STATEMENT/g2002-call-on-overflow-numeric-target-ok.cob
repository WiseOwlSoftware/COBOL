      *>--- conformance-case
      *> id: g2002-call-on-overflow-numeric-target-ok
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2002-call-on-overflow-numeric-target: the item
      *> is alphanumeric and holds the name of the contained program,
      *> so the CALL is made and the ON OVERFLOW phrase is not
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A      PIC X(4) VALUE "AAAA".
       01 TARGET PIC X(8) VALUE "G2CLC02S".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL TARGET USING A ON OVERFLOW DISPLAY "OVERFLOW" END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLC02S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED WITH " L
           EXIT PROGRAM.
       END PROGRAM G2CLC02S.
       END PROGRAM G2CLC02.
