      *>--- conformance-case
      *> id: seconds_from_formatted_time_literal_formats
      *> rules: [AR-15.79.3-1, RV-15.79.1-p2, 2014-AR-15.74.2-1,
      *>    2014-RV-15.74-p2,
      *>    2014-RV-15.6-T22.68, 2014-AR-15.74.2-3, AR-15.79.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.74.2 AR1: "Argument-1 shall be a national or
      *> alphanumeric literal." The legal side: literals of both
      *> classes, each with an argument-2 of its own class. §2014:15.74
      *> p2: "The type of the function is numeric."
      *>
      *> The function is numeric, so it is an operand of an arithmetic
      *> expression, whichever class its arguments have: a compiler
      *> that gave it the type of argument-1 would refuse the COMPUTE.
      *> 12:34:56 is 12 x 3600 + 34 x 60 + 56 = 45296 seconds, twice it
      *> 90592; the combined format of the third reference gives the
      *> seconds of its time portion, 3661.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(6).
       01  N-E PIC Z(5)9.
       01  NT PIC N(6) VALUE N"123456".
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION SECONDS-FROM-FORMATTED-TIME
               ("hh:mm:ss" "12:34:56").
           MOVE N TO N-E.
           DISPLAY N-E.
           COMPUTE N = 2 * FUNCTION SECONDS-FROM-FORMATTED-TIME
               (N"hhmmss" NT).
           MOVE N TO N-E.
           DISPLAY N-E.
           COMPUTE N = FUNCTION SECONDS-FROM-FORMATTED-TIME
               ("YYYY-MM-DDThh:mm:ss" "2014-03-15T01:01:01").
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
