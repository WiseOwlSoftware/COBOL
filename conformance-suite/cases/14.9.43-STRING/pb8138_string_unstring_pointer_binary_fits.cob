      *>--- conformance-case
      *> id: pb8138_string_unstring_pointer_binary_fits
      *> rules: [SR-14.9.43.3-7, SR-14.9.48.3-6,
      *>    2014-SR-14.9.39.2-7, 2014-SR-14.9.44.2-6,
      *>    2002-SR-14.8.39.2-6, 2002-SR-14.8.44.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8138 - the size of a STRING or UNSTRING pointer whose
      *> usage gives its range and which has no PICTURE.
      *> STRING, §2023:14.9.43.3 SR7 (§2002:14.8.39.2 SR6,
      *> §2014:14.9.39.2 SR7) and UNSTRING, §2023:14.9.48.3 SR6
      *> (§2002:14.8.44.2 SR6, §2014:14.9.44.2 SR6): the pointer is "of
      *> sufficient size to contain a value equal to 1 plus the size of
      *> the data item referenced".
      *> USAGE clause, §2023:13.18.60.4 GR12 (§2002:13.16.58.3 GR11,
      *> §2014:13.18.60.3 GR11): BINARY-CHAR is below 128, BINARY-CHAR
      *> UNSIGNED below 256, BINARY-SHORT below 32768.
      *> THE BOUNDARY, accepted: 126 characters and a pointer below 128,
      *> 254 and a pointer below 256, 32766 and a pointer below 32768.
      *> Each statement passes over the whole item, so each pointer ends
      *> as 1 plus its size, the largest value its usage must hold: 127,
      *> 255 and 32767. One character more is refused:
      *> pb8138-string-pointer-binary-char and its siblings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8138K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C126 PIC X(126) VALUE ALL "A".
       01 D126 PIC X(126).
       01 C254 PIC X(254) VALUE ALL "B".
       01 D254 PIC X(254).
       01 C32K PIC X(32766) VALUE ALL "C".
       01 D32K PIC X(32766).
       01 P1 BINARY-CHAR.
       01 P2 BINARY-CHAR UNSIGNED.
       01 P3 BINARY-SHORT.
       01 E PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO P1 P2 P3.
           STRING C126 DELIMITED BY SIZE INTO D126 WITH POINTER P1.
           STRING C254 DELIMITED BY SIZE INTO D254 WITH POINTER P2.
           STRING C32K DELIMITED BY SIZE INTO D32K WITH POINTER P3.
           PERFORM SHOW-POINTERS.
           MOVE 1 TO P1 P2 P3.
           UNSTRING C126 INTO D126 WITH POINTER P1.
           UNSTRING C254 INTO D254 WITH POINTER P2.
           UNSTRING C32K INTO D32K WITH POINTER P3.
           PERFORM SHOW-POINTERS.
           STOP RUN.
       SHOW-POINTERS.
           MOVE P1 TO E.
           DISPLAY E.
           MOVE P2 TO E.
           DISPLAY E.
           MOVE P3 TO E.
           DISPLAY E.
