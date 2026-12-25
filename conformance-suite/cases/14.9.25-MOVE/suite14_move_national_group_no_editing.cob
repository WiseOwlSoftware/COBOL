      *>--- conformance-case
      *> id: suite14_move_national_group_no_editing
      *> rules: [2002-GR-14.8.24.3-4, 2014-GR-14.9.24.3-6,
      *>    GR-14.9.25.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.3 GR6 (§2002:14.8.24.3 GR4, §2023:14.9.25.4
      *> GR6): "When a national group item is referenced in a MOVE
      *> statement, no editing or de-editing takes place."
      *> NG and NH are national groups whose one item is
      *> national-edited (NN/NN) or numeric-edited (ZZ9.9). The first
      *> MOVE of each pair names the item and edits; the second names
      *> the group and stores the characters of the sender as they are,
      *> with spaces after them.
      *> NI holds one numeric-edited item, IE. IE is 120, the value 12
      *> with a zero inserted: MOVE IE de-edits it to 12, MOVE NI moves
      *> the three characters, the value 120.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WAA5D164.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG GROUP-USAGE NATIONAL.
           02  NE PIC NN/NN.
       01  NH GROUP-USAGE NATIONAL.
           02  ZE PIC ZZ9.9.
       01  NI GROUP-USAGE NATIONAL.
           02  IE PIC 990.
       01  N PIC 9(4).
       01  NX PIC ZZZ9.
       01  A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCD" TO NE
           MOVE FUNCTION DISPLAY-OF (NG) TO A
           DISPLAY "<" A ">"
           MOVE N"ABCD" TO NG
           MOVE FUNCTION DISPLAY-OF (NG) TO A
           DISPLAY "<" A ">"
           MOVE N"012" TO ZE
           MOVE FUNCTION DISPLAY-OF (NH) TO A
           DISPLAY "<" A ">"
           MOVE N"012" TO NH
           MOVE FUNCTION DISPLAY-OF (NH) TO A
           DISPLAY "<" A ">"
           MOVE N"12" TO IE
           MOVE IE TO N
           MOVE N TO NX
           DISPLAY "<" NX ">"
           MOVE NI TO N
           MOVE N TO NX
           DISPLAY "<" NX ">"
           STOP RUN.
