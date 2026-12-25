      *>--- conformance-case
      *> id: w85_pb7024_native_media_round_trip
      *> rules: [1985-GR-VIII.2.3.4-2, 1985-GR-IX.2.3.4-2,
      *>    2014-FMT-12.4.4.1, GR-13.18.13.4-7, 1985-GR-VII.3.4.4-2]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of "The native character
      *> set is assumed for data on the external media"
      *> (§1985:VIII.2.3.4 GR2 for a relative file, §1985:IX.2.3.4 GR2
      *> for an indexed file; neither organization has a CODE-SET
      *> clause). Whatever the native set is, every character of it
      *> has a place on the medium, so a record holding letters of
      *> both cases, a digit, a space, a quotation mark, LOW-VALUE and
      *> HIGH-VALUE (the lowest and highest characters of the native
      *> sequence, the program sequence here: §1985:VI.4.4.4 GR6,
      *> §1985:VI.4.5.4 GR5, GR6) is written, read back, and equals,
      *> character for character, the image it was built from. The
      *> lowercase letter is built by LOWER-CASE ("Z"), since a native
      *> set need not hold lowercase letters: "If the computer
      *> character set does not include lowercase letters, no changes
      *> take place" (§1989:A.2.22.4 RV3), and the round trip holds
      *> either way. No
      *> line shows a native place: the program compares the record
      *> with its own image and displays the outcome and the
      *> statuses, all successful completions (00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "W85MEDR"
               ORGANIZATION IS RELATIVE ACCESS IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS-R.
           SELECT IDX-F ASSIGN TO "W85MEDX"
               ORGANIZATION IS INDEXED ACCESS IS RANDOM
               RECORD KEY IS XK FILE STATUS IS FS-X.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  R-REC.
           05 R-D PIC X(7).
       FD  IDX-F.
       01  X-REC.
           05 XK  PIC X(2).
           05 X-D PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS-R PIC XX VALUE SPACES.
       01  FS-X PIC XX VALUE SPACES.
       01  RK PIC 9(4) VALUE ZERO.
       01  IMG PIC X(7) VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           MOVE "AZ9 " TO IMG.
           MOVE FUNCTION LOWER-CASE ("Z") TO IMG (2:1).
           MOVE QUOTE TO IMG (5:1).
           MOVE LOW-VALUE TO IMG (6:1).
           MOVE HIGH-VALUE TO IMG (7:1).
           OPEN OUTPUT REL-F.
           MOVE 1 TO RK.
           MOVE IMG TO R-D.
           WRITE R-REC INVALID KEY DISPLAY "R WRITE INVALID".
           DISPLAY "R WRITE=" FS-R.
           CLOSE REL-F.
           OPEN INPUT REL-F.
           MOVE SPACES TO R-D.
           MOVE 1 TO RK.
           READ REL-F INVALID KEY DISPLAY "R READ INVALID".
           DISPLAY "R READ=" FS-R.
           IF R-D = IMG
               DISPLAY "R ROUNDTRIP YES"
           ELSE
               DISPLAY "R ROUNDTRIP NO".
           CLOSE REL-F.
           OPEN OUTPUT IDX-F.
           MOVE "K1" TO XK.
           MOVE IMG TO X-D.
           WRITE X-REC INVALID KEY DISPLAY "X WRITE INVALID".
           DISPLAY "X WRITE=" FS-X.
           CLOSE IDX-F.
           OPEN INPUT IDX-F.
           MOVE SPACES TO X-D.
           MOVE "K1" TO XK.
           READ IDX-F INVALID KEY DISPLAY "X READ INVALID".
           DISPLAY "X READ=" FS-X.
           IF X-D = IMG
               DISPLAY "X ROUNDTRIP YES"
           ELSE
               DISPLAY "X ROUNDTRIP NO".
           CLOSE IDX-F.
           STOP RUN.
