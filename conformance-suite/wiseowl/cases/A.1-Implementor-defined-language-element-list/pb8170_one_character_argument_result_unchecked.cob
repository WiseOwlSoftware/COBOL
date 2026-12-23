      *>--- conformance-case
      *> id: pb8170_one_character_argument_result_unchecked
      *> rules: [DOC-A.1-90, 2014-AR-15.23.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8170 - an argument that shall be one character long
      *> and is not, with EC-ARGUMENT-FUNCTION checking not enabled:
      *> "the implementor defines the result of the function reference"
      *> (§2002:15.2 p3, §2014:15.3 p5, §2023:15.3 AR14).
      *> docs/conformance row DOC-A.1-90 defines it:
      *>   ORD          a numeric result is 0 (no ordinal position:
      *>                the lowest is 1)
      *>   DISPLAY-OF   spaces, as many as argument-1 has characters:
      *>   NATIONAL-OF  RV4 of both takes the returned length from
      *>                argument-1, which the rejection of argument-2
      *>                leaves intact
      *> The length is read by FUNCTION LENGTH and the content by a
      *> bracketed DISPLAY. The legal references beside them show what
      *> each function returns for an argument of one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8170U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN     PIC N(3) VALUE N"ABC".
       01  A      PIC X(4) VALUE "abcd".
       01  L      PIC 9 VALUE 1.
       01  CNT    PIC 9 VALUE 0.
       01  G.
           05  E  PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
       01  O      PIC 9(3).
       01  M      PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION ORD(A(1:L)) TO O.
           DISPLAY "ORD 1 " O.
           DISPLAY "DISPLAY-OF 1 [" FUNCTION DISPLAY-OF(NN A(1:L)) "]".
           DISPLAY "NATIONAL-OF 1 ["
               FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(A NN(1:L))) "]".
           MOVE 2 TO L.
           MOVE FUNCTION ORD(A(1:L)) TO O.
           DISPLAY "ORD 2 " O.
           MOVE FUNCTION ORD(G) TO O.
           DISPLAY "ORD 0 " O.
           DISPLAY "DISPLAY-OF 2 [" FUNCTION DISPLAY-OF(NN A(1:L)) "]".
           DISPLAY "DISPLAY-OF 0 [" FUNCTION DISPLAY-OF(NN G) "]".
           DISPLAY "NATIONAL-OF 2 ["
               FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(A NN(1:L))) "]".
           COMPUTE M =
               FUNCTION LENGTH(FUNCTION NATIONAL-OF(A NN(1:L))).
           DISPLAY "LENGTH " M.
           STOP RUN.
