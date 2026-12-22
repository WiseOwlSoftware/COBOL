      *>--- conformance-case
      *> id: pb7820-flag-native-word-omitted
      *> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7820 - 2002 7.2.12.3 GR2 (2014 7.3.13.3 GR2):
      *> "flagging is enabled for any operation that uses or has the
      *> potential to use native arithmetic".  A numeric or integer
      *> function with a binary-long argument is one (2002 8.8.1.3),
      *> and leaving out the word FUNCTION (8.4.2.2.2 SR2) changes
      *> nothing.  An ADD CORRESPONDING is one ADD for each pair of
      *> corresponding items (14.8.2.3 GR5).  Not flagged: ABS of a
      *> decimal item, LENGTH (it reads no value) and an ADD
      *> CORRESPONDING whose pair is decimal.
      *> The program reads its own listing (option listing=on) and
      *> prints the line number of each warning of the directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7820B.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO
               "pb7820-flag-native-word-omitted.lst".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 B1 USAGE BINARY-LONG VALUE 7.
       01 M PIC 9(5) VALUE 2.
       01 GB.
          05 F1 USAGE BINARY-LONG VALUE 3.
          05 F2 PIC 9(3) VALUE 4.
       01 GD.
          05 F1 PIC 9(5) VALUE 1.
       01 GC.
          05 F2 PIC 9(5) VALUE 1.
       PROCEDURE DIVISION.
       P0.
       >>FLAG-NATIVE-ARITHMETIC
           DISPLAY FUNCTION ABS (B1)
           DISPLAY ABS (B1)
           MOVE MAX (B1 M) TO M
           DISPLAY M
           DISPLAY ABS (M)
           DISPLAY LENGTH (B1)
           ADD CORRESPONDING GB TO GD
           ADD CORRESPONDING GB TO GC
           DISPLAY F1 OF GD " " F2 OF GC
       >>FLAG-NATIVE-ARITHMETIC OFF
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL7391"
                               DISPLAY L (1:6)
                           END-IF
                           MOVE SPACES TO L
                           MOVE 0 TO N
                       ELSE
                           IF N < 132
                               ADD 1 TO N
                               MOVE ONE-CH TO L (N:1)
                           END-IF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE LST
           STOP RUN.
