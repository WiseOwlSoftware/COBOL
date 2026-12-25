      *>--- conformance-case
      *> id: 2002-RV-15_15-p2
      *> rules: [2002-RV-15.8-p2, 2014-RV-15.9-p2, 2002-RV-15.22-p2,
      *>    2014-RV-15.24-p2, 2002-RV-15.60-p2, 2014-RV-15.68-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of ANNUITY (§2002:15.8 p2), E (§2002:15.22 p2)
      *> and PI (§2002:15.60 p2): each is an arithmetic operand and
      *> gives the fraction its value has. ANNUITY (0, 4) is 1 / 4. Of
      *> type integer the lines hold no fraction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9999.
       01 D PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ANNUITY (0, 4) * 2
           MOVE R TO D
           DISPLAY D
           COMPUTE R = FUNCTION E
           MOVE R TO D
           DISPLAY D
           COMPUTE R = FUNCTION PI - 3
           MOVE R TO D
           DISPLAY D
           STOP RUN.
