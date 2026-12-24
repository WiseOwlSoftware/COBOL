      *>--- conformance-case
      *> id: pb8258_move_strong_subordinate_two_receivers
      *> rules: [2002-GR-14.8.24.3-1, 2014-GR-14.9.24.3-1, GR-14.9.25.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR1, §2014:14.9.24.3 GR1, §2023:14.9.25.4
      *>   GR1: a subscript of identifier-1 "is evaluated only once,
      *>   immediately before data is moved to the first of the
      *>   receiving operands", so MOVE T OF A (I) TO T OF A (2) ...
      *>   sends one value, whatever the first store changes.
      *> The sender is a group subordinate to a strongly-typed item
      *>   that holds a pointer: strongly typed itself (§2023:8.5.3.1)
      *>   with no TYPE clause of its own (kb/Work PB8258).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8258.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "v".
       01 ST TYPEDEF STRONG.
          05 T OCCURS 3.
             10 P USAGE POINTER.
             10 Q PIC X(2).
             10 I PIC 9.
       01 A TYPE ST.
       01 B TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE A B.
           SET P OF A (1) TO ADDRESS OF V.
           MOVE "ab" TO Q OF A (1). MOVE 3 TO I OF A (1).
           MOVE "cd" TO Q OF A (3). MOVE 1 TO I OF A (3).
           MOVE T OF A (I OF A (1)) TO T OF A (1) T OF B (2)
              T OF B (3).
           DISPLAY Q OF A (1) I OF A (1) Q OF B (2) I OF B (2)
              Q OF B (3) I OF B (3).
           IF P OF A (1) = NULL DISPLAY "NULL" END-IF.
           SET P OF A (2) TO ADDRESS OF V.
           MOVE T OF A (2) TO T OF B (1) T OF B (2).
           IF P OF B (1) = ADDRESS OF V AND P OF B (2) = P OF A (2)
              DISPLAY "THE ADDRESS" END-IF.
           STOP RUN.
