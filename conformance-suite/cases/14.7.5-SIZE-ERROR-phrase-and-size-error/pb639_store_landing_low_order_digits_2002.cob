      *>--- conformance-case
      *> id: pb639_store_landing_low_order_digits_2002
      *> rules: [GR-14.7.5-L3.4]
      *> accept: [2002]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> PB639 - a store whose alignment to the receiver's scale passes
      *> the width of the compiler's carrier must still see the size
      *> error, never a wrapped value that happens to fit.
      *>
      *> §2002:14.6.4: the size error condition exists "if, after radix
      *> point alignment and any rounding specified by the ROUNDED
      *> phrase, the absolute value of the result of an arithmetic
      *> statement exceeds the largest value that may be contained in
      *> the associated resultant data item"; with the SIZE ERROR phrase
      *> "the content of that resultant identifier is not changed from
      *> the content that existed at the start of the execution of the
      *> arithmetic statement". Without the phrase the condition is the
      *> fatal EC-SIZE-TRUNCATION, after which, with checking off, "the
      *> implementor defines ... how any receiving operands are
      *> affected" (§2002:14.5.12.1.2 GR5); so every oversized COMPUTE
      *> here carries the phrase. A MOVE has no size error: "The data
      *> is aligned by decimal point and is moved to the receiving
      *> digit positions with zero fill or truncation on either end as
      *> required" (§2002:14.5.8 GR1a).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE SPEC, never read off
      *> a run:
      *>
      *> WIDE / EDIT / ROUND / BIN: 10**30 (31 digits) aligned at scale 9
      *> is 10**39, far past PIC S9(9)V9(9), so ON SIZE ERROR runs and
      *> each receiver keeps its prior value: 7 for the fixed, ROUNDED
      *> and BINARY receivers (+000000007.000000000), and 0 for the
      *> numeric-edited WZ ("        0.000000000"). The same alignment
      *> WRAPPED modulo 2**128 is -123822295.304634368, which fits, so a
      *> wrapping store would run NOT ON SIZE ERROR and overwrite.
      *>
      *> MOVE: the same 10**30 moved to WM keeps the LOW-ORDER 18 digits
      *> of 10**39 at scale 9, all zero: +000000000.000000000.
      *>
      *> FIT: 123.456 fits the receiver exactly, so the landing is not a
      *> blanket zero.
      *>
      *> SIZE / ECST: 340282366920938463463374607432 is ceil(2**128 /
      *> 10**9), so aligning it at scale 9 gives a 39-digit value -
      *> further from zero than PIC S9(9)V9(9) permits - and the phrase
      *> fires with WS unchanged at 7. The same alignment WRAPPED is
      *> 340282366920938463463374607432 * 10**9 - 2**128 = 231788544,
      *> i.e. +0.231788544, inside the capacity. ECST re-runs it under
      *> >>TURN EC-SIZE CHECKING ON: "If an EC-SIZE exception condition
      *> exists during the execution of the arithmetic statement other
      *> than during item identification and a SIZE ERROR phrase is
      *> specified for the statement" the phrase processes it, and the
      *> condition is EC-SIZE-TRUNCATION (§2002:14.6.4), which
      *> EXCEPTION-STATUS reports in its 31-character field.
      *> Every result is shown through the numeric-edited SHOW, so the
      *> printed form is fixed by its picture (§2002:14.8.10.3 GR1).
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB639STORE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WC    PIC S9(9)V9(9) VALUE 7.
       01 WM    PIC S9(9)V9(9) VALUE 7.
       01 WR    PIC S9(9)V9(9) VALUE 7.
       01 WF    PIC S9(9)V9(9) VALUE 7.
       01 WS    PIC S9(9)V9(9) VALUE 7.
       01 WB    PIC S9(9)V9(9) BINARY VALUE 7.
       01 WZ    PIC Z(8)9.9(9).
       01 SHOW  PIC +9(9).9(9).
       PROCEDURE DIVISION.
           COMPUTE WC = 1000000000000000000000000000000
               ON SIZE ERROR
                   MOVE WC TO SHOW
                   DISPLAY "WIDE=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WC TO SHOW
                   DISPLAY "WIDE=NOSE " SHOW
           END-COMPUTE.
           MOVE 1000000000000000000000000000000 TO WM.
           MOVE WM TO SHOW.
           DISPLAY "MOVE=" SHOW.
           MOVE 0 TO WZ.
           COMPUTE WZ = 1000000000000000000000000000000
               ON SIZE ERROR DISPLAY "EDIT=SE " WZ
               NOT ON SIZE ERROR DISPLAY "EDIT=NOSE " WZ
           END-COMPUTE.
           COMPUTE WR ROUNDED = 1000000000000000000000000000000
               ON SIZE ERROR
                   MOVE WR TO SHOW
                   DISPLAY "ROUND=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WR TO SHOW
                   DISPLAY "ROUND=NOSE " SHOW
           END-COMPUTE.
           COMPUTE WB = 1000000000000000000000000000000
               ON SIZE ERROR
                   MOVE WB TO SHOW
                   DISPLAY "BIN=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WB TO SHOW
                   DISPLAY "BIN=NOSE " SHOW
           END-COMPUTE.
           COMPUTE WF = 123.456.
           MOVE WF TO SHOW.
           DISPLAY "FIT=" SHOW.
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=NOSE " SHOW
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING ON
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR DISPLAY "ECST=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "ECST=NOSE"
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING OFF
           STOP RUN.
       END PROGRAM PB639STORE02.
