      *>--- conformance-case
      *> id: test_numval_family_several_embedded_spaces
      *> rules: [RV-15.93.4-1, RV-15.94.4-1, RV-15.95.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.93.4 RV1 b) 1. (§2023:15.94.4 and §2023:15.95.4 the
      *> same): "if one or more spaces are embedded within a string of
      *> numeric characters, the returned value is the position of the
      *> first non-space character following the spaces." The older
      *> editions say it in a note. With two spaces after the first
      *> digit that is position 4, with three position 5. Fails if the
      *> value is the position after the first space (3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 99.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TEST-NUMVAL("0  1") TO R
           MOVE R TO E
           DISPLAY "NUMVAL 2 SPACES " E
           MOVE FUNCTION TEST-NUMVAL("0   1") TO R
           MOVE R TO E
           DISPLAY "NUMVAL 3 SPACES " E
           MOVE FUNCTION TEST-NUMVAL-C("0  1") TO R
           MOVE R TO E
           DISPLAY "NUMVAL-C 2 SPACES " E
           MOVE FUNCTION TEST-NUMVAL-C("0   1") TO R
           MOVE R TO E
           DISPLAY "NUMVAL-C 3 SPACES " E
           MOVE FUNCTION TEST-NUMVAL-F("0  1E+2") TO R
           MOVE R TO E
           DISPLAY "NUMVAL-F 2 SPACES " E
           MOVE FUNCTION TEST-NUMVAL-F("0   1E+2") TO R
           MOVE R TO E
           DISPLAY "NUMVAL-F 3 SPACES " E
           STOP RUN.
