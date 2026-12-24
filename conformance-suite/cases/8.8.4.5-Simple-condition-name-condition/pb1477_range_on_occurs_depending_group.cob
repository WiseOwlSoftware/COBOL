      *>--- conformance-case
      *> id: pb1477_range_on_occurs_depending_group
      *> rules: [2014-GR-8.8.4.1.4.2-1, GR-8.8.4.5.3-1,
      *>    2002-GR-8.8.4.1.4.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB1477: a condition-name's range on a group that
      *> holds an occurs-depending table.
      *> Only the part of the table the current N gives is used
      *> (§2002:13.16.36.3 GR8a), and a figurative constant takes
      *> the length of the item it is compared with
      *> (§2002:8.3.1.2.5.3 GR2b).
      *> With N = 2 the group is XX: ALL X is XX, and Z extended
      *> with a space is above it, so the value is in the range.
      *> With N = 3 and W in the third element it is XXW, below
      *> XXX, and outside.
      *> The range names its alphabet: with no IN phrase the
      *> implementor defines the sequence (§2002:14.6.7 GR2).
      *> Fails if the constant is repeated to the maximum length
      *> while the group is read at its current length: XX is below
      *> XXXXX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODORNG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  GV.
           88  GV-RNGX VALUE ALL "X" THRU "Z" IN ISO-SEQ.
           05  GE PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "Y" TO GV
           MOVE 2 TO N
           MOVE ALL "X" TO GV
           IF GV-RNGX
               DISPLAY "XX IN RANGE"
           ELSE
               DISPLAY "WRONG: XX NOT IN RANGE"
           END-IF
           MOVE 3 TO N
           MOVE "W" TO GE (3)
           IF GV-RNGX
               DISPLAY "WRONG: XXW IN RANGE"
           ELSE
               DISPLAY "XXW NOT IN RANGE"
           END-IF
           STOP RUN.
