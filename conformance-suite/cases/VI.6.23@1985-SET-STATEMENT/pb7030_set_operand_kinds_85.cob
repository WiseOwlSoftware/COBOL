      *>--- conformance-case
      *> id: pb7030_set_operand_kinds_85
      *> rules: [1985-SR-VI.6.23.3-2, 1985-SR-VI.6.23.3-3,
      *>     1985-SR-VI.6.23.3-4, 1985-SR-VI.6.23.3-5,
      *>     1985-SR-VI.6.23.3-6, 1985-GR-VI.6.23.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR2 - format 1 operands are index data items
      *> (IXD) or elementary integers (N, PIC 9) as well as index-names
      *> (I, J). L1: SET I TO N (2) sets the index to occurrence 2; L2:
      *> SET J TO I; L3: SET IXD TO J, then IXD equals I. SR3, SR4 -
      *> format 2's identifier-3 is an elementary numeric integer (STEP-1,
      *> 2) and integer-1 is a positive integer: L4 SET I UP BY STEP
      *> gives 4; L5 SET I DOWN BY 1 gives 3; the signed form L6, SET I
      *> UP BY -1, gives 2 (the integers of UP and DOWN may be signed).
      *> L7: SET N TO I gives the occurrence number of I, here 4 after
      *> SET I TO 4, so N is 4.
      *> SR5, GR6 - format 3: SW1 is an implementor-defined external
      *> switch (docs/conformance/7/DOC-A.1-191.md): after SET SW1 TO ON
      *> its ON STATUS condition SW1-ON is true (L8), after SET SW1 TO
      *> OFF its OFF STATUS condition SW1-OFF is true (L9).
      *> SR6 - format 4: ST-Y is a condition-name of the conditional
      *> variable ST; SET ST-Y TO TRUE makes ST its value "Y" (L10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030Y1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  TE PIC X OCCURS 5 INDEXED BY I J.
       01  IXD USAGE INDEX.
       01  N PIC 9 VALUE 2.
       01  STEP-1 PIC 9 VALUE 2.
       01  NA PIC X.
       01  ST PIC X VALUE "N".
           88  ST-Y VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           SET I TO N.
           IF I = 2 DISPLAY "L1 I 2" ELSE DISPLAY "L1 BAD".
           SET J TO I.
           IF J = 2 DISPLAY "L2 J 2" ELSE DISPLAY "L2 BAD".
           SET IXD TO J.
           IF IXD = I DISPLAY "L3 IXD I" ELSE DISPLAY "L3 BAD".
           SET I UP BY STEP-1.
           IF I = 4 DISPLAY "L4 UP BY ID" ELSE DISPLAY "L4 BAD".
           SET I DOWN BY 1.
           IF I = 3 DISPLAY "L5 DOWN BY 1" ELSE DISPLAY "L5 BAD".
           SET I UP BY -1.
           IF I = 2 DISPLAY "L6 UP BY -1" ELSE DISPLAY "L6 BAD".
           SET I TO 4.
           SET N TO I.
           MOVE N TO NA.
           DISPLAY "L7 N " NA.
           SET SW1 TO ON.
           IF SW1-ON DISPLAY "L8 ON" ELSE DISPLAY "L8 BAD".
           SET SW1 TO OFF.
           IF SW1-OFF DISPLAY "L9 OFF" ELSE DISPLAY "L9 BAD".
           SET ST-Y TO TRUE.
           DISPLAY "L10 " ST.
           STOP RUN.
