      *>--- conformance-case
      *> id: pb8170_ord_argument_length_85
      *> rules: [1989-AR-A.2.31.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Not placed at 2002: there the breach sets
      *> EC-ARGUMENT-FUNCTION (§2002:15.2 p3) and the run goes on
      *> with checking off, so this output, which ends at the breach,
      *> is no 2002 result (pb8170_one_character_argument_at_run_time).
      *> NOT PORTABLE: the result of a function whose argument breaks
      *> its rules is undefined at COBOL-85.
      *> kb/Work PB8170 - §1989:A.2.31.3 AR1: "Argument-1 must be one
      *> character in length and must be class alphabetic or
      *> alphanumeric." The length of A (1:L) is the value of L. When
      *> the arguments "do not have values within the permissible
      *> range, then the result of such a reference is undefined"
      *> (§1989:A.2.2 p3), and the Correction Amendment "allows an
      *> implementation of amended third Standard COBOL to terminate
      *> processing" (§1993:p.B-46); D-85-ARGUMENT-BREACH does so.
      *> EXPECTED: L = 1 is legal and compares equal with ORD of the
      *> same character, BEFORE is shown, L = 2 ends the run, so AFTER
      *> is never shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8170E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X(4) VALUE "abcd".
       01  L  PIC 9 VALUE 1.
       01  O  PIC 9(9).
       PROCEDURE DIVISION.
       P1.
           IF FUNCTION ORD (A (1:L)) = FUNCTION ORD ("a")
               DISPLAY "SAME".
           MOVE 2 TO L.
           DISPLAY "BEFORE".
           COMPUTE O = FUNCTION ORD (A (1:L)).
           DISPLAY "AFTER".
           STOP RUN.
