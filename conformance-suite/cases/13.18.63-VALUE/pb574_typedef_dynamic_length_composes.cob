*>--- conformance-case
*> id: pb574_typedef_dynamic_length_composes
*> rules: [SR-13.18.63.3-1, 2014-GR-8.5.3-p1, 2014-SR-13.18.63.2-1]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
      *> kb/Work PB574 - a TYPE clause composes a DYNAMIC LENGTH subordinate.
      *> ISO 13.18.57.4 GR2 a): the subject of a TYPE entry "is a group whose
      *> subordinate elements have the same names, descriptions, and hierarchy as
      *> the subordinate elements of type-name-1", so D IN R is a dynamic-length
      *> elementary item exactly as the inline D IN Q is, and FUNCTION LENGTH of
      *> each after MOVE "ABCDE" is 5 (8.5.1.10: a dynamic-length item's length
      *> is the length of its current content).
      *> MEASURED ON THE TREE THE NOTE WAS FILED FROM: the TYPE copy dropped the
      *> DYNAMIC LENGTH clause and D IN R answered 1 (fixed by kb/Work PB522).
      *> Twin: negative/pb574-group-value-typedef-dynamic-length (13.18.63.3 SR1
      *> reached through the same composition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB574DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 D PIC X DYNAMIC LENGTH.
       01 R TYPE T.
       01 Q.
          05 D PIC X DYNAMIC LENGTH.
01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
01  FN-LENGTH-E2 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO D IN R.
           MOVE "ABCDE" TO D IN Q.
           MOVE FUNCTION LENGTH (D IN R) TO FN-LENGTH-E1
           MOVE FUNCTION LENGTH (D IN Q) TO FN-LENGTH-E2
           DISPLAY "TYPE=" FN-LENGTH-E1
                   " INLINE=" FN-LENGTH-E2.
           DISPLAY "R=[" D IN R "]".
           STOP RUN.
