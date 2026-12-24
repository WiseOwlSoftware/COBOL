*>--- conformance-case
*> id: pb2967_float_result_wide_binary_receiver_size_error
*> rules: []
*> accept: [2002]
*> requires: [2002-B.3-3, 2002-B.3-5]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: every result is formed by native arithmetic, "an implementor-defined method of evaluating an arithmetic
*>   expression" (§2002:8.8.1.2); an intermediate too large for it is a size error only where "the implementor defines that
*>   the range of values allowed for the intermediate data item is to be checked" (§2002:14.6.4 GR4), and whether a
*>   float-long item holds 1.0E40 is the implementor's: "The size and permitted range of values for these fields is defined
*>   by the implementor" (§2002:13.16.58.3 GR12).
      *> kb/Work PB2967 - a floating-point result too large for a wide BINARY receiver is a SIZE ERROR, never a saturated store.
      *>
      *> The size error condition exists "if, after radix point alignment and any rounding specified by the ROUNDED phrase,
      *> the absolute value of the result of an arithmetic statement exceeds the largest value that may be contained in the
      *> associated resultant data item" (§2002:14.6.4 GR3), and with the SIZE ERROR phrase "the values of all of the
      *> resultant data items remain unchanged" (§2002:14.6.4).
      *>
      *> RS is PIC S9(19) BINARY, RU PIC 9(19) BINARY and RFX PIC S9(19)V99 BINARY, so the largest values are 10**19 - 1
      *> and 10**19 - 0.01. Every oversized result below is far larger, derived by hand:
      *>   VARIANCE(A, 1), A = 10**29: mean = (10**29 + 1) / 2, variance = ((A - 1) / 2)**2 = about 2.5E+57.
      *>   EXP10(45) = 10**45 (the equivalent expression 10 ** argument-1).
      *>   A ** 1.5 = 10**43.5 = about 3.2E+43.
      *>   F1 = 1.0E+40 and F2 = -1.0E+40 (FLOAT-LONG items).
      *> A store that saturated an oversized value to the receiver's carrier maximum would take NOT ON SIZE ERROR; the legs
      *> reach that store through an intrinsic (VARIANCE, EXP10), native **, and a float-long operand. The PIC S9(18) DISPLAY
      *> receiver R18 is a control that raises; EXP10(18) = 10**18 and F1 / F1 = 1 are in-range controls that store.
      *> Each receiver is shown through a numeric-edited item, whose picture fixes the DISPLAY output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2967W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(30) VALUE 100000000000000000000000000000.
       01 F1 USAGE FLOAT-LONG VALUE 1.0E40.
       01 F2 USAGE FLOAT-LONG VALUE -1.0E40.
       01 RS PIC S9(19) BINARY VALUE 7.
       01 RU PIC 9(19) BINARY VALUE 7.
       01 RFX PIC S9(19)V99 BINARY VALUE 7.
       01 R18 PIC S9(18) VALUE 7.
       01 ES  PIC -(19)9.
       01 EU  PIC Z(18)9.
       01 EF  PIC -(19)9.99.
       01 E18 PIC -(18)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE RS = FUNCTION VARIANCE(A, 1)
               ON SIZE ERROR DISPLAY "VARIANCE-SIGNED SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "VARIANCE-SIGNED STORED"
           END-COMPUTE
           MOVE RS TO ES
           DISPLAY "RS=" ES
           COMPUTE R18 = FUNCTION VARIANCE(A, 1)
               ON SIZE ERROR DISPLAY "VARIANCE-DISPLAY SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "VARIANCE-DISPLAY STORED"
           END-COMPUTE
           MOVE R18 TO E18
           DISPLAY "R18=" E18
           COMPUTE RU = FUNCTION EXP10(45)
               ON SIZE ERROR DISPLAY "EXP10-UNSIGNED SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "EXP10-UNSIGNED STORED"
           END-COMPUTE
           MOVE RU TO EU
           DISPLAY "RU=" EU
           COMPUTE RFX = FUNCTION EXP10(45)
               ON SIZE ERROR DISPLAY "EXP10-SCALED SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "EXP10-SCALED STORED"
           END-COMPUTE
           MOVE RFX TO EF
           DISPLAY "RFX=" EF
           COMPUTE RS = A ** 1.5
               ON SIZE ERROR DISPLAY "POWER SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "POWER STORED"
           END-COMPUTE
           MOVE RS TO ES
           DISPLAY "RS=" ES
           COMPUTE RS = F1 * 1
               ON SIZE ERROR DISPLAY "COMP2-POSITIVE SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "COMP2-POSITIVE STORED"
           END-COMPUTE
           MOVE RS TO ES
           DISPLAY "RS=" ES
           COMPUTE RS = F2 * 1
               ON SIZE ERROR DISPLAY "COMP2-NEGATIVE SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "COMP2-NEGATIVE STORED"
           END-COMPUTE
           MOVE RS TO ES
           DISPLAY "RS=" ES
           COMPUTE RS = FUNCTION EXP10(18)
               ON SIZE ERROR DISPLAY "EXP10-INRANGE SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "EXP10-INRANGE STORED"
           END-COMPUTE
           MOVE RS TO ES
           DISPLAY "RS=" ES
           COMPUTE RU = F1 / F1
               ON SIZE ERROR DISPLAY "COMP2-INRANGE SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "COMP2-INRANGE STORED"
           END-COMPUTE
           MOVE RU TO EU
           DISPLAY "RU=" EU
           STOP RUN.
