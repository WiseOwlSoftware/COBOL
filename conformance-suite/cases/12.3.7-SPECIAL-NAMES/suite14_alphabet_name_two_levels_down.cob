      *>--- conformance-case
      *> id: suite14_alphabet_name_two_levels_down
      *> rules: [GR-12.3.7.4-1, 2014-GR-12.3.6.3-1, 2002-GR-12.2.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.3 GR1: "apply to each directly or indirectly
      *> contained source unit"
      *> The program two levels down sorts by an alphabet-name that only
      *> the outermost program declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YAW3JX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "Y" "X".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1YAW3JX2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YAW3JX2.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1YAW3JX3"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YAW3JX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XYZ" TO T
           SORT E ASCENDING E COLLATING SEQUENCE IS AL
           DISPLAY T
           EXIT PROGRAM.
       END PROGRAM W1YAW3JX3.
       END PROGRAM W1YAW3JX2.
       END PROGRAM W1YAW3JX.
