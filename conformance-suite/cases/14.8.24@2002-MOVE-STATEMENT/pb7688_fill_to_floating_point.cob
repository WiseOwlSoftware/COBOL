      *>--- conformance-case
      *> id: pb7688_fill_to_floating_point
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> requires: [2002-B.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the number of digits a figurative constant has
      *> when it is moved to a floating-point item is the
      *> implementor's.
      *> kb/Work PB7688. §2002:14.8.24.3 GR4b: a figurative constant
      *> sender is an unsigned integer whose "number of digits is the
      *> same as the number of digits in the receiving operand". A
      *> floating-point description gives no digit count; the
      *> determination (docs/conformance/3.10) is the longest integer
      *> the item holds exactly, 7 digits in FLOAT-SHORT and 15 in
      *> FLOAT-LONG. LOW-VALUE of the program collating sequence is
      *> the digit 7, so it sends a number in the same way. Each value
      *> is moved to an integer item and shown from there; an item
      *> wider than the digits shows that no more were sent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7688.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ALF7.
       SPECIAL-NAMES.
           ALPHABET ALF7 IS "7".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 N  PIC 9(18).
       01 X REDEFINES N PIC X(18).
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "5" TO FS.
           MOVE FS TO N.
           DISPLAY X.
           MOVE ALL "9" TO FL.
           MOVE FL TO N.
           DISPLAY X.
           MOVE LOW-VALUE TO FS FL.
           MOVE FS TO N.
           DISPLAY X.
           MOVE FL TO N.
           DISPLAY X.
           STOP RUN.
